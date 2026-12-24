import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';

/// "20% off up to ₹750 · not on deals".
String describePromo(PromoVm vm) {
  final p = vm.promo;
  final off = p.type == PromoType.percent
      ? '${p.percentOff}% off${p.maxDiscountPaise == null ? '' : ' up to ${Money.format(p.maxDiscountPaise!)}'}'
      : '${Money.format(p.amountOffPaise ?? 0)} off';
  final rules = <String>[
    if (p.minGuests > 1) 'min ${p.minGuests} guests',
    if (p.minOrderPaise > 0) 'min order ${Money.format(p.minOrderPaise)}',
    if (p.firstBookingOnly) 'first booking only',
    if (!p.stacksWithDeals) 'not on deals',
  ];
  return rules.isEmpty ? off : '$off · ${rules.join(' · ')}';
}

void copyPromo(BuildContext context, String code) {
  Clipboard.setData(ClipboardData(text: code));
  Toast.show(context, '$code copied');
}

/// Scratch a coupon, then copy its code.
Future<void> openScratchCard(BuildContext context, PromoVm vm) => BottomSheetX.show<void>(
  context,
  title: 'Your scratch card',
  overNav: true,
  builder: (_) => _ScratchSheet(vm: vm),
);

class _ScratchSheet extends ConsumerStatefulWidget {
  const _ScratchSheet({required this.vm});

  final PromoVm vm;

  @override
  ConsumerState<_ScratchSheet> createState() => _ScratchSheetState();
}

class _ScratchSheetState extends ConsumerState<_ScratchSheet> {
  bool _open = false;

  Future<void> _reveal() async {
    if (_open) return;
    setState(() => _open = true);
    // If this doesn't save, the card is simply there to scratch again.
    await ref.read(promoRepositoryProvider).markScratched(widget.vm.promo.id);
    if (mounted) ref.invalidate(myPromosProvider);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.vm.promo;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            DecoratedBox(
              position: DecorationPosition.foreground,
              decoration: BoxDecoration(
                borderRadius: AppRadii.cardR,
                border: Border.all(width: AppSizes.outline),
              ),
              child: Stack(
                children: <Widget>[
                  ScratchCard(
                    revealed: _open,
                    onRevealed: _reveal,
                    child: Container(
                      color: AppColors.skyLight,
                      width: double.infinity,
                      constraints: const BoxConstraints(minHeight: 190),
                      padding: const EdgeInsets.all(AppSpacing.xl),
                      child: Semantics(
                        liveRegion: _open,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Text(p.title, style: AppText.h2, textAlign: TextAlign.center),
                            const SizedBox(height: AppSpacing.sm),
                            Sticker(p.code, angle: 0, shadow: false),
                            const SizedBox(height: AppSpacing.sm),
                            Text(describePromo(widget.vm), style: AppText.small, textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  ),
                  if (_open) const Positioned.fill(child: IgnorePointer(child: AppLottie(AppLotties.confetti, decorative: true))),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            Text('Valid till ${p.endsAt.longDate}', style: AppText.small, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.lg),
            if (_open)
              AppButton(
                label: 'Copy code',
                icon: Icons.copy_rounded,
                onPressed: () {
                  copyPromo(context, p.code);
                  Navigator.of(context).pop();
                },
              )
            else
              AppButton.ghost(label: 'Show it without scratching', onPressed: _reveal),
          ],
        ),
      ),
    );
  }
}
