import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'scratch_sheet.dart';

/// Available codes with live validity, and a box to check any code.
class PromoCodesScreen extends ConsumerStatefulWidget {
  const PromoCodesScreen({super.key});

  @override
  ConsumerState<PromoCodesScreen> createState() => _PromoCodesScreenState();
}

class _PromoCodesScreenState extends ConsumerState<PromoCodesScreen> {
  final _code = TextEditingController();
  String? _message;
  bool _ok = false;

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  void _check(List<PromoVm> codes) {
    final c = _code.text.trim().toUpperCase();
    if (c.isEmpty) return;
    final match = codes.where((p) => p.promo.code == c).firstOrNull;
    setState(() {
      if (match == null) {
        _ok = false;
        _message = 'That code doesn’t exist or has ended.';
      } else if (!match.usable) {
        _ok = false;
        _message = match.reason ?? 'You can’t use this code right now.';
      } else {
        _ok = true;
        _message = '${match.promo.code} is valid: ${describePromo(match)}. Enter it at checkout.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final codes = ref.watch(myPromosProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Promo codes'),
      body: AsyncView<List<PromoVm>>(
        value: codes,
        onRetry: () => ref.invalidate(myPromosProvider),
        skeleton: const SkeletonList(count: 3, withAvatar: false),
        builder: (context, list) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  AppCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                        const Text('Have a code?', style: AppText.title),
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: TextField(
                                controller: _code,
                                textCapitalization: TextCapitalization.characters,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _check(list),
                                onChanged: (_) => _message == null ? null : setState(() => _message = null),
                                style: AppText.body.copyWith(color: AppColors.ink),
                                decoration: const InputDecoration(hintText: 'Enter code'),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            AppButton.secondary(label: 'Check', expand: false, onPressed: () => _check(list)),
                          ],
                        ),
                        if (_message != null) ...<Widget>[
                          const SizedBox(height: AppSpacing.sm),
                          Semantics(
                            liveRegion: true,
                            child: Text(
                              _message!,
                              style: AppText.small.copyWith(color: _ok ? AppColors.green : AppColors.danger, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Semantics(header: true, child: const Text('Available to you', style: AppText.h3)),
                  const SizedBox(height: AppSpacing.md),
                  if (list.isEmpty)
                    const EmptyState(
                      compact: true,
                      icon: Icons.local_offer_outlined,
                      title: 'No codes right now',
                      message: 'Watch your notifications for weekend drops.',
                    ),
                  for (final vm in list)
                    Padding(
                      padding: const EdgeInsets.only(bottom: AppSpacing.md),
                      child: vm.toScratch
                          ? _Covered(vm: vm)
                          : Opacity(
                              opacity: vm.usable ? 1 : 0.6,
                              child: TicketCard(
                                color: vm.usable ? AppColors.surface : AppColors.bg,
                                main: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: <Widget>[
                                    Text(vm.promo.code, style: AppText.h3),
                                    Text(vm.promo.title, style: AppText.bodyStrong),
                                    Text(describePromo(vm), style: AppText.caption),
                                    Text(
                                      vm.usable ? 'Valid till ${vm.promo.endsAt.longDate}' : (vm.reason ?? 'Not available'),
                                      style: AppText.caption.copyWith(color: vm.usable ? AppColors.muted : AppColors.danger),
                                    ),
                                  ],
                                ),
                                stub: vm.usable
                                    ? AppButton.ghost(
                                        label: 'Copy',
                                        semanticLabel: 'Copy ${vm.promo.code}',
                                        size: AppButtonSize.small,
                                        onPressed: () => copyPromo(context, vm.promo.code),
                                      )
                                    : const AppIcon(Icons.block_rounded, color: AppColors.muted, semanticLabel: 'Not available'),
                              ),
                            ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A coupon still under its foil. It opens in a sheet, so scratching doesn't
/// scroll the page.
class _Covered extends StatelessWidget {
  const _Covered({required this.vm});

  final PromoVm vm;

  @override
  Widget build(BuildContext context) => AppCard(
    color: AppColors.sun,
    border: Border.all(width: AppSizes.outline),
    onTap: () => openScratchCard(context, vm),
    semanticLabel: 'Scratch card. A discount coupon, valid till ${vm.promo.endsAt.longDate}.',
    child: Row(
      children: <Widget>[
        const IconTile(Icons.redeem_rounded, size: 48, color: AppColors.surface),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Text('Scratch to reveal', style: AppText.h3),
              Text('Discount coupon · till ${vm.promo.endsAt.longDate}', style: AppText.caption.copyWith(color: AppColors.ink)),
            ],
          ),
        ),
        const AppIcon(Icons.chevron_right_rounded),
      ],
    ),
  );
}
