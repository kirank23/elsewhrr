import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/string_x.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'night_sky.dart';

/// Book blind. Clues unlock through the week; the experience is revealed 24 h
/// before. Free swap until the reveal.
class MysteryScreen extends ConsumerStatefulWidget {
  const MysteryScreen({super.key});

  @override
  ConsumerState<MysteryScreen> createState() => _MysteryScreenState();
}

class _MysteryScreenState extends ConsumerState<MysteryScreen> {
  Timer? _t;
  bool _swapping = false;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  Future<void> _swap(MysteryVm vm) async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Swap for something else?',
      message: 'We’ll cancel your mystery booking and refund you in full. Then pick anything you like.',
      confirmLabel: 'Swap for free',
    );
    if (!ok || !mounted) return;
    setState(() => _swapping = true);
    final trips = await ref.read(bookingRepositoryProvider).watchMyTrips().first;
    final trip = trips.where((t) => t.booking.code == vm.bookingCode).firstOrNull;
    if (trip == null) {
      if (mounted) setState(() => _swapping = false);
      return;
    }
    final r = await ref.read(bookingRepositoryProvider).cancel(trip.booking.id, reason: 'Mystery swap');
    if (!mounted) return;
    setState(() => _swapping = false);
    r.fold((q) {
      ref.invalidate(mysteryProvider);
      Toast.show(context, 'Swapped. ${Money.format(q.totalPaise)} is on its way back.', kind: ToastKind.success);
      context.go(Routes.explore);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final mystery = ref.watch(mysteryProvider);
    return NightSky.page(
      child: AppScaffold(
        gradient: false,
        backgroundColor: Colors.transparent,
        topBar: const _DarkBar(),
        bottomBar: switch (mystery.value) {
          final MysteryVm vm when vm.bookingCode == null && vm.card.nextSlot != null => BookBar(
            price: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                PriceText(paise: vm.card.nextSlot!.deal?.dealPricePaise ?? vm.card.experience.pricePaise, suffix: ' / person'),
                Text('${vm.card.nextSlot!.seatsLeft} seats left', style: AppText.caption.copyWith(color: AppColors.ink)),
              ],
            ),
            cta: AppButton(
              label: 'Book blind',
              variant: AppButtonVariant.sun,
              tall: true,
              expand: false,
              onPressed: () => openCheckout(context, ref, vm.card.nextSlot!.slot.id),
            ),
          ),
          _ => null,
        },
        body: AsyncView<MysteryVm>(value: mystery, onRetry: () => ref.invalidate(mysteryProvider), builder: (context, vm) => _body(vm)),
      ),
    );
  }

  Widget _body(MysteryVm vm) {
    final now = ref.read(clockProvider).now();
    final booked = vm.bookingCode != null;
    final slot = vm.card.nextSlot;
    final untilReveal = vm.revealAt.difference(now);
    final n = vm.clues.length;
    int unlocked = 1;
    if (booked) {
      for (int i = 0; i < n; i++) {
        final at = vm.revealAt.subtract(Duration(days: n - 1 - i));
        if (!now.isBefore(at)) unlocked = i + 1;
      }
      unlocked = unlocked.clamp(1, n);
    }
    final e = vm.card.experience;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              AppCard(
                color: AppColors.night,
                border: _edge,
                shadow: false,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(vm.revealed ? 'REVEALED' : 'MYSTERY · ${vm.card.city.name.toUpperCase()}', style: AppText.overline.copyWith(color: AppColors.sky)),
                    const SizedBox(height: AppSpacing.xs),
                    Text(vm.revealed ? e.title : 'Something special, somewhere in ${vm.card.city.name}', style: AppText.h2.copyWith(color: AppColors.sun)),
                    const SizedBox(height: AppSpacing.sm),
                    if (slot != null) Text(slot.slot.startsAt.dayTime, style: AppText.bodyStrong.copyWith(color: AppColors.onInk)),
                    const SizedBox(height: AppSpacing.md),
                    if (!vm.revealed)
                      Row(
                        children: <Widget>[
                          const AppIcon(Icons.lock_clock_rounded, color: AppColors.onInk),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: Text(
                              untilReveal.isNegative ? 'Revealing now…' : 'Revealed in ${formatCountdown(untilReveal)} · ${vm.revealAt.dayTime}',
                              style: AppText.small.copyWith(color: AppColors.onInk, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ],
                      )
                    else
                      Text(e.summary.sentence, style: AppText.body.copyWith(color: AppColors.onInk)),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              Semantics(
                header: true,
                child: Text('Clues', style: AppText.h3.copyWith(color: AppColors.onInk)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                booked ? 'A new clue unlocks each day before the reveal.' : 'Book to unlock the rest of the clues.',
                style: AppText.small.copyWith(color: AppColors.mutedOnInk),
              ),
              const SizedBox(height: AppSpacing.md),
              for (int i = 0; i < n; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: _Clue(index: i + 1, text: vm.clues[i], locked: i >= unlocked && !vm.revealed),
                ),
              const SizedBox(height: AppSpacing.xl),
              if (!booked && slot != null) ...<Widget>[
                const InfoNote('Not feeling it? Swap for free any time before the reveal.', icon: Icons.swap_horiz_rounded),
              ] else if (!booked)
                Text('No mystery sessions open right now. Check back on Monday.', style: AppText.body.copyWith(color: AppColors.onInk)),
              if (booked) ...<Widget>[
                AppButton(label: 'View my booking', variant: AppButtonVariant.sun, onPressed: () => context.push(Routes.booking(vm.bookingCode!))),
                if (!vm.revealed && !untilReveal.isNegative) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(label: 'Swap for free', loading: _swapping, onPressed: _swapping ? null : () => _swap(vm)),
                ],
                if (vm.revealed) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AppButton.secondary(label: 'See full details', onPressed: () => context.push(Routes.experience(e.slug))),
                ],
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// A faint edge, so the cards stand out from the sky.
final Border _edge = Border.all(color: AppColors.mutedOnInk.withValues(alpha: 0.3));

/// Back button and highlighted title on the night sky, clear of its moon.
class _DarkBar extends StatelessWidget implements PreferredSizeWidget {
  const _DarkBar();

  @override
  Size get preferredSize => const Size.fromHeight(60);

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.md, AppSpacing.xs, 72, AppSpacing.xs),
        child: Row(
          children: <Widget>[
            AppIconButton(
              icon: Icons.arrow_back_rounded,
              label: 'Back',
              filled: true,
              onPressed: () => context.canPop() ? context.pop() : context.go(Routes.explore),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: HighlightText(
                'Mystery Saturday',
                highlight: 'Mystery',
                style: AppText.h2.copyWith(color: AppColors.onInk),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Clue extends StatelessWidget {
  const _Clue({required this.index, required this.text, required this.locked});

  final int index;
  final String text;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 28,
          height: 28,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: locked ? AppColors.locked : AppColors.sun, shape: BoxShape.circle),
          child: locked
              ? const AppIcon(Icons.lock_rounded, size: 14, color: AppColors.ink)
              : Text('$index', style: AppText.small.copyWith(fontWeight: FontWeight.w800)),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: locked
              ? ImageFiltered(
                  imageFilter: ImageFilter.blur(sigmaX: 5, sigmaY: 5),
                  child: ExcludeSemantics(
                    child: Text(text, style: AppText.body.copyWith(color: AppColors.mutedOnInk)),
                  ),
                )
              : Text(text, style: AppText.body.copyWith(color: AppColors.onInk)),
        ),
      ],
    );
    return Semantics(
      label: locked ? 'Clue $index, locked' : 'Clue $index: $text',
      child: AppCard(
        color: AppColors.night,
        border: _edge,
        shadow: false,
        child: ExcludeSemantics(child: content),
      ),
    );
  }
}
