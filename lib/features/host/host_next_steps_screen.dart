import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../core/money.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/host_providers.dart';
import 'host_help.dart';

/// Application status (before approval) and the six-step onboarding list.
class HostNextStepsScreen extends ConsumerWidget {
  const HostNextStepsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final host = ref.watch(myHostProvider);
    final app = ref.watch(myApplicationProvider).value;
    final h = host.value;
    final done = h == null ? 0 : OnboardingSteps.done(h.onboardingSteps);
    final total = OnboardingSteps.all.length;
    final name = h?.shortName;
    return AppScaffold(
      topBar: TopBar(
        title: h == null
            ? 'Next steps'
            : done == total
            ? 'You’re live, $name'
            : 'You’re almost live, $name',
        highlight: h == null ? null : 'live',
        fallbackRoute: h == null ? Routes.profile : Routes.host,
        actions: <Widget>[
          if (h != null)
            Padding(
              padding: const EdgeInsets.only(right: AppSpacing.sm),
              child: Sticker('$done of $total done', angle: 3),
            ),
        ],
      ),
      body: AsyncView<Host?>(
        value: host,
        onRetry: () => ref.invalidate(myHostProvider),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        isEmpty: (h) => h == null && app == null,
        empty: EmptyState(
          icon: Icons.storefront_outlined,
          title: 'No application yet',
          message: 'Apply to host and we’ll guide you through setup.',
          actionLabel: 'Become a host',
          onAction: () => context.push(Routes.hostApply),
        ),
        builder: (context, h) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  if (h == null) _Application(app: app!) else _Checklist(host: h, app: app),
                  const SizedBox(height: AppSpacing.xl),
                  _HostTools(live: h != null && done == total),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Application extends StatelessWidget {
  const _Application({required this.app});

  final HostApplication app;

  @override
  Widget build(BuildContext context) {
    final s = app.status;
    final steps = <(String, String, bool)>[
      ('Application sent', app.createdAt.longDate, true),
      ('Review by our team', 'Usually within 2 days', s != HostApplicationStatus.submitted),
      ('Trial visit', app.trialVisitAt == null ? 'Pick a day below' : app.trialVisitAt!.dayTime, s == HostApplicationStatus.approved),
      ('Approved', 'Switch to host mode and publish your first listing', s == HostApplicationStatus.approved),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text(app.businessName, style: AppText.h2),
        const SizedBox(height: AppSpacing.xs),
        StatusPill(
          label: switch (s) {
            HostApplicationStatus.submitted => 'Submitted',
            HostApplicationStatus.trialScheduled => 'Trial visit scheduled',
            HostApplicationStatus.approved => 'Approved',
            HostApplicationStatus.rejected => 'Not approved',
          },
          color: s == HostApplicationStatus.rejected ? AppColors.dangerLight : AppColors.skyLight,
        ),
        const SizedBox(height: AppSpacing.xl),
        for (final (i, st) in steps.indexed) _Step(index: i + 1, title: st.$1, subtitle: st.$2, done: st.$3, last: i == steps.length - 1),
        if (s == HostApplicationStatus.rejected) ...<Widget>[
          const SizedBox(height: AppSpacing.lg),
          if (app.adminNote != null) Text(app.adminNote!, style: AppText.body),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'Apply again', onPressed: () => context.push(Routes.hostApply)),
        ],
        if (s == HostApplicationStatus.submitted && app.trialVisitAt == null)
          const _DoNext(number: 3, title: 'Book your trial visit', text: _trialText, child: _TrialDates()),
      ],
    );
  }
}

const String _trialText = 'Someone from our team joins one of your sessions for free. It’s how we keep every Elsewhrr experience great.';

class _Checklist extends ConsumerWidget {
  const _Checklist({required this.host, required this.app});

  final Host host;
  final HostApplication? app;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final steps = host.onboardingSteps;
    final done = OnboardingSteps.done(steps);
    final total = OnboardingSteps.all.length;
    final next = OnboardingSteps.next(steps);
    final listings = ref.watch(hostListingsProvider).value ?? const <ListingVm>[];
    final draft = listings.where((l) => l.experience.status == ExperienceStatus.draft).firstOrNull;
    final visit = app?.trialVisitAt;
    final visitBooked = visit != null && visit.isAfter(ref.watch(clockProvider).now());

    String subtitle(String key, String text) => switch (key) {
      OnboardingSteps.trialVisit when visitBooked => 'Booked for ${visit.dayTime}',
      OnboardingSteps.payout when host.payoutStatus == HostPayoutStatus.pending => 'Razorpay is checking your details',
      OnboardingSteps.payout when host.payoutStatus == HostPayoutStatus.actionNeeded => 'Razorpay needs something else from you',
      OnboardingSteps.goLive when done == total - 1 => 'Our team is checking your listing. We’ll tell you when it’s live.',
      _ => text,
    };

    Widget? action(String key) => switch (key) {
      OnboardingSteps.firstListing => AppButton(
        label: draft == null ? 'Create your listing' : 'Continue your listing',
        onPressed: () => context.push(draft == null ? Routes.newListing : Routes.editListing(draft.experience.id)),
      ),
      OnboardingSteps.trialVisit => visitBooked ? null : const _TrialDates(),
      OnboardingSteps.payout => AppButton(
        label: host.payoutStatus == HostPayoutStatus.notStarted ? 'Set up payouts' : 'Open payout setup',
        onPressed: () => context.push(Routes.hostPayout),
      ),
      OnboardingSteps.goLive => AppButton.secondary(label: 'See your listings', onPressed: () => context.push(Routes.hostListings)),
      _ => null,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        StepBar(done: done, total: total),
        const SizedBox(height: AppSpacing.xl),
        for (final (i, (key, title, text)) in OnboardingSteps.all.indexed)
          if (key == next)
            _DoNext(number: i + 1, title: title, text: subtitle(key, text), child: action(key))
          else
            _Step(
              index: i + 1,
              title: title,
              subtitle: subtitle(key, text),
              done: steps[key] ?? false,
              last: i == total - 1 || OnboardingSteps.all[i + 1].$1 == next,
              action: key == OnboardingSteps.payout && !(steps[key] ?? false)
                  ? AppButton.secondary(label: 'Set up payouts', size: AppButtonSize.small, expand: false, onPressed: () => context.push(Routes.hostPayout))
                  : null,
            ),
        if (done == total) ...<Widget>[AppButton(label: 'Go to Today', onPressed: () => context.go(Routes.host)), const SizedBox(height: AppSpacing.lg)],
        const AppCard(color: AppColors.greenLight, shadow: false, child: _Keep()),
      ],
    );
  }
}

/// The one step to do now.
class _DoNext extends StatelessWidget {
  const _DoNext({required this.number, required this.title, required this.text, this.child});

  final int number;
  final String title;
  final String text;
  final Widget? child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.xl),
    child: AppCard(
      color: AppColors.sunLight,
      pop: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Align(
            alignment: Alignment.centerLeft,
            child: Sticker('Do this next', color: AppColors.coral),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('$number · $title', style: AppText.h3),
          const SizedBox(height: AppSpacing.xs),
          Text(text, style: AppText.small),
          if (child != null) ...<Widget>[const SizedBox(height: AppSpacing.md), child!],
        ],
      ),
    ),
  );
}

/// The next four weekend mornings for the team's free visit.
class _TrialDates extends ConsumerStatefulWidget {
  const _TrialDates();

  @override
  ConsumerState<_TrialDates> createState() => _TrialDatesState();
}

class _TrialDatesState extends ConsumerState<_TrialDates> {
  static const int _hour = 9;
  late final List<DateTime> _days = () {
    final today = ref.read(clockProvider).now().ist;
    return <DateTime>[
      for (var i = 2; i < 18; i++)
        if (DateTime(today.year, today.month, today.day + i).weekday >= DateTime.saturday) fromIst(today.year, today.month, today.day + i, _hour),
    ].take(4).toList();
  }();
  late DateTime _day = _days.first;
  bool _busy = false;

  Future<void> _confirm() async {
    setState(() => _busy = true);
    final r = await ref.read(hostRepositoryProvider).bookTrialVisit(_day);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (_) => Toast.show(context, 'Booked. See you ${_day.dayTime}.', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[for (final d in _days) AppChip(label: d.dayMonth, selected: d == _day, onTap: () => setState(() => _day = d))],
      ),
      const SizedBox(height: AppSpacing.md),
      AppButton(label: 'Confirm ${_day.dayTime}', loading: _busy, onPressed: _busy ? null : _confirm),
    ],
  );
}

/// Guide, photo shoot, rules and a person to ask.
class _HostTools extends ConsumerWidget {
  const _HostTools({required this.live});

  /// Nothing to wait for any more.
  final bool live;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: <Widget>[
      Text(live ? 'Host tools' : 'While you wait', style: AppText.h3),
      const SizedBox(height: AppSpacing.md),
      ShortcutGrid(
        items: <Shortcut>[
          Shortcut(label: '2-min host guide', icon: Icons.menu_book_rounded, color: AppColors.sunLight, onTap: () => openHostGuide(context, ref)),
          Shortcut(label: 'Free photo shoot', icon: Icons.photo_camera_rounded, onTap: () => chatWithHostTeam(context, ref, 'Free photo shoot')),
          Shortcut(label: 'Host rules', icon: Icons.description_rounded, color: AppColors.greenLight, onTap: () => context.push(Routes.legalDocument('terms'))),
        ],
      ),
      const SizedBox(height: AppSpacing.md),
      AppButton.ghost(
        label: 'Questions? Chat with the host team',
        icon: Icons.chat_bubble_outline_rounded,
        expand: true,
        onPressed: () => chatWithHostTeam(context, ref, 'Host setup'),
      ),
    ],
  );
}

class _Step extends StatelessWidget {
  const _Step({required this.index, required this.title, required this.subtitle, required this.done, required this.last, this.action});

  final int index;
  final String title;
  final String subtitle;
  final bool done;
  final bool last;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: '$title, ${done ? 'done' : 'to do'}. $subtitle',
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Column(
              children: <Widget>[
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.green : AppColors.surface,
                    border: Border.all(width: AppSizes.outline),
                  ),
                  child: done
                      ? const AppIcon(Icons.check_rounded, size: 18, color: AppColors.onInk)
                      : Text('$index', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                ),
                if (!last) Expanded(child: Container(width: 2, color: AppColors.ink)),
              ],
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      title,
                      style: done ? AppText.bodyStrong.copyWith(decoration: TextDecoration.lineThrough, color: AppColors.muted) : AppText.bodyStrong,
                    ),
                    Text(subtitle, style: AppText.caption),
                    if (action != null) ...<Widget>[const SizedBox(height: AppSpacing.sm), action!],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Links to what the host keeps of each booking.
class _Keep extends ConsumerWidget {
  const _Keep();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final rate = ref.watch(hostCommissionProvider).value?.current.rateBps;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(
          rate == null ? 'You keep most of every booking' : 'You keep ${Money.formatBps(10000 - rate)} of every booking',
          style: AppText.h2,
        ),
        const SizedBox(height: AppSpacing.xs),
        Text('Before GST on our fee. No fees until you get bookings, and we pay every Friday.', style: AppText.smallMuted),
        const SizedBox(height: AppSpacing.md),
        AppButton(
          label: 'How commission works',
          variant: AppButtonVariant.sun,
          size: AppButtonSize.small,
          expand: false,
          onPressed: () => context.push(Routes.hostCommission),
        ),
      ],
    );
  }
}
