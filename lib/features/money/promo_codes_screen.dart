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
        _message = '${match.promo.code} is valid: ${_describe(match)}. Enter it at checkout.';
      }
    });
  }

  static String _describe(PromoVm vm) {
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
                              style: AppText.small.copyWith(color: _ok ? AppColors.success : AppColors.danger, fontWeight: FontWeight.w600),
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
                      child: Opacity(
                        opacity: vm.usable ? 1 : 0.6,
                        child: AppCard(
                          child: Row(
                            children: <Widget>[
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                                decoration: BoxDecoration(
                                  color: vm.usable ? AppColors.sunLight : AppColors.background,
                                  borderRadius: AppRadii.smR,
                                  border: Border.all(color: AppColors.sun),
                                ),
                                child: Text(vm.promo.code, style: AppText.small.copyWith(fontWeight: FontWeight.w800, letterSpacing: 1)),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(vm.promo.title, style: AppText.bodyStrong),
                                    Text(_describe(vm), style: AppText.caption),
                                    Text(
                                      vm.usable ? 'Valid till ${vm.promo.endsAt.longDate}' : (vm.reason ?? 'Not available'),
                                      style: AppText.caption.copyWith(color: vm.usable ? AppColors.muted : AppColors.danger),
                                    ),
                                  ],
                                ),
                              ),
                              if (vm.usable)
                                AppIconButton(
                                  icon: Icons.copy_rounded,
                                  label: 'Copy ${vm.promo.code}',
                                  onPressed: () {
                                    Clipboard.setData(ClipboardData(text: vm.promo.code));
                                    Toast.show(context, '${vm.promo.code} copied');
                                  },
                                ),
                            ],
                          ),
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
