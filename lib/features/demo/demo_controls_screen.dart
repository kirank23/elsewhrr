import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/router.dart';
import '../../app/routes.dart';
import '../../core/app_info.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';
import '../passport/passport_providers.dart';

/// Hidden demo panel: switch user, time travel, scripted events, fault
/// injection, reset, and the in-app demo script.
class DemoControlsScreen extends ConsumerStatefulWidget {
  const DemoControlsScreen({super.key});

  static const Map<DemoEvent, (String, String, IconData)> events = <DemoEvent, (String, String, IconData)>{
    DemoEvent.friendPays: ('Friend pays their share', 'Next unpaid share on Rohan’s split booking', Icons.person_add_alt_1_rounded),
    DemoEvent.allFriendsPay: ('All friends pay', 'Confirms the split booking', Icons.groups_rounded),
    DemoEvent.splitHoldExpires: ('Split hold expires', 'Unpaid seats are dropped, the rest is confirmed', Icons.timer_off_outlined),
    DemoEvent.hostChecksInRohan: ('Host checks Rohan in', 'Sidequests progress', Icons.qr_code_scanner_rounded),
    DemoEvent.hostCancelsSession: ('Host cancels a session', 'Refund, goodwill credit and a notification', Icons.event_busy_rounded),
    DemoEvent.newDealOnWishlist: ('New deal on a wishlisted experience', 'Sends a deal notification', Icons.local_offer_rounded),
    DemoEvent.listingApproved: ('Listing approved by admin', 'Oldest pending listing goes live', Icons.verified_rounded),
    DemoEvent.supportReply: ('New support reply', 'Priya replies on an open ticket', Icons.support_agent_rounded),
  };

  @override
  ConsumerState<DemoControlsScreen> createState() => _DemoControlsScreenState();
}

class _DemoControlsScreenState extends ConsumerState<DemoControlsScreen> {
  DemoEvent? _running;
  String? _switching;
  bool _resetting = false;

  DemoRepository get _demo => ref.read(demoRepositoryProvider);

  Future<void> _switch(DemoAccount a) async {
    setState(() => _switching = a.userId);
    final r = await ref.read(authRepositoryProvider).switchUser(a.userId);
    if (!mounted) return;
    setState(() => _switching = null);
    r.fold((s) {
      HapticFeedback.selectionClick();
      Toast.show(context, 'Signed in as ${a.name}', kind: ToastKind.success);
      context.go(homeFor(s));
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _travel(Duration by) async {
    await _demo.travel(by);
    if (mounted) setState(() {});
  }

  Future<void> _morning() async {
    final r = await _demo.travelToNextExperienceMorning();
    if (!mounted) return;
    setState(() {});
    r.fold((t) => Toast.show(context, 'It’s now ${t.dayTime}', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _trigger(DemoEvent e) async {
    setState(() => _running = e);
    final r = await _demo.trigger(e);
    if (!mounted) return;
    setState(() => _running = null);
    r.fold((msg) => Toast.show(context, msg, kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _faults(FaultSettings s) async {
    await _demo.setFaults(s);
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Reset demo data?',
      message: 'Every booking, review, stamp and change made during the demo is wiped and fresh seed data is built. You stay signed in.',
      confirmLabel: 'Reset',
      destructive: true,
    );
    if (!ok || !mounted) return;
    setState(() => _resetting = true);
    await _demo.resetData();
    if (!mounted) return;
    setState(() => _resetting = false);
    Toast.show(context, 'Demo data reset', kind: ToastKind.success);
  }

  Future<void> _script() async {
    final text = await rootBundle.loadString('DEMO_SCRIPT.md');
    if (!mounted) return;
    await BottomSheetX.show<void>(
      context,
      title: 'Demo script',
      builder: (_) => SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xxl),
        child: SafeArea(top: false, child: MarkdownText(text)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionProvider).value;
    final faults = ref.watch(faultSettingsProvider).value ?? _demo.faults;
    final now = ref.watch(clockProvider).now();
    final offset = _demo.clockOffset;
    final signedIn = session != null;
    return AppScaffold(
      topBar: TopBar(title: 'Demo controls', subtitle: 'Elsewhrr ${AppInfo.version} · demo build', fallbackRoute: signedIn ? homeFor(session) : Routes.welcome),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                AppCard(
                  color: AppColors.skyLight,
                  shadow: false,
                  onTap: _script,
                  child: const Row(
                    children: <Widget>[
                      AppIcon(Icons.menu_book_rounded),
                      SizedBox(width: AppSpacing.md),
                      Expanded(child: Text('Open the 7-minute demo script', style: AppText.bodyStrong)),
                      AppIcon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
                if (kDebugMode) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  AppCard(
                    onTap: () => context.push(Routes.designSystem),
                    child: const Row(
                      children: <Widget>[
                        AppIcon(Icons.palette_rounded),
                        SizedBox(width: AppSpacing.md),
                        Expanded(child: Text('Design system', style: AppText.bodyStrong)),
                        AppIcon(Icons.chevron_right_rounded),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Switch user',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                for (final a in _demo.accounts)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      onTap: _switching != null ? null : () => _switch(a),
                      color: session?.userId == a.userId ? AppColors.sun : AppColors.surface,
                      semanticLabel: 'Switch to ${a.name}, ${a.role}${session?.userId == a.userId ? ', current user' : ''}',
                      child: Row(
                        children: <Widget>[
                          Avatar(name: a.name, size: AppSizes.avatarMd),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: <Widget>[
                                Text(a.name, style: AppText.bodyStrong),
                                Text(a.role, style: AppText.caption),
                              ],
                            ),
                          ),
                          if (_switching == a.userId)
                            const AppIcon(Icons.hourglass_top_rounded, color: AppColors.muted, semanticLabel: 'Working')
                          else if (session?.userId == a.userId)
                            const AppIcon(Icons.check_circle_rounded),
                        ],
                      ),
                    ),
                  ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Games',
                  subtitle: 'Area quests and the squad are always on.',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      for (final g in LaterGame.values)
                        ToggleRow(title: g.title, subtitle: g.description, value: gameOn(ref, g), onChanged: (v) => _demo.setFlag(g.key, v)),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Sidequests',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                SettingsGroup(
                  children: <Widget>[
                    ToggleRow(
                      title: 'I’m at the quest',
                      subtitle: 'Check-in finds you at the spot and uses a sample photo.',
                      value: ref.watch(demoAtSpotProvider),
                      onChanged: (v) => ref.read(demoAtSpotProvider.notifier).set(v),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Time travel',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text(now.dayTime, style: AppText.h3),
                      Text(
                        offset == Duration.zero
                            ? 'Real time'
                            : 'Shifted ${offset.isNegative ? '−' : '+'}${offset.abs().inHours} h ${offset.abs().inMinutes % 60} min from real time',
                        style: AppText.caption,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.sm,
                        children: <Widget>[
                          AppChip(label: '+1 hour', icon: Icons.schedule_rounded, onTap: () => _travel(const Duration(hours: 1))),
                          AppChip(label: '+1 day', icon: Icons.today_rounded, onTap: () => _travel(const Duration(days: 1))),
                          AppChip(label: 'Next experience, 5:45 am', icon: Icons.wb_twilight_rounded, onTap: signedIn ? _morning : null),
                          AppChip(
                            label: 'Back to now',
                            icon: Icons.restore_rounded,
                            onTap: offset == Duration.zero
                                ? null
                                : () async {
                                    await _demo.resetClock();
                                    if (mounted) setState(() {});
                                  },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Events',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                if (!signedIn) const Text('Sign in (or switch user) to trigger events.', style: AppText.caption),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      for (final (i, e) in DemoEvent.values.indexed) ...<Widget>[
                        if (i > 0) const Divider(height: 1, color: AppColors.divider),
                        SettingsRow(
                          title: DemoControlsScreen.events[e]!.$1,
                          subtitle: DemoControlsScreen.events[e]!.$2,
                          icon: DemoControlsScreen.events[e]!.$3,
                          trailing: _running == e
                              ? const AppIcon(Icons.hourglass_top_rounded, color: AppColors.muted, semanticLabel: 'Working')
                              : const AppIcon(Icons.play_arrow_rounded, color: AppColors.ink),
                          onTap: !signedIn || _running != null ? null : () => _trigger(e),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'Network and states',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      Text('Latency', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: AppSpacing.sm),
                      Wrap(
                        spacing: AppSpacing.sm,
                        children: <Widget>[
                          for (final (l, label) in <(LatencyMode, String)>[
                            (LatencyMode.off, 'Off'),
                            (LatencyMode.normal, 'Normal'),
                            (LatencyMode.slow, 'Slow (3 s)'),
                          ])
                            AppChip(
                              label: label,
                              selected: faults.latency == l,
                              onTap: () => _faults(faults.copyWith(latency: l)),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      ToggleRow(
                        title: 'Fail next request',
                        subtitle: 'Shows the error state once.',
                        value: faults.failNext,
                        onChanged: (v) => _faults(faults.copyWith(failNext: v)),
                      ),
                      ToggleRow(
                        title: 'Simulate offline',
                        subtitle: 'Cached data with an offline banner',
                        value: faults.offline,
                        onChanged: (v) => _faults(faults.copyWith(offline: v)),
                      ),
                      ToggleRow(
                        title: 'Force update screen',
                        value: faults.forceUpdate,
                        onChanged: (v) => _faults(faults.copyWith(forceUpdate: v)),
                      ),
                      ToggleRow(
                        title: 'Maintenance screen',
                        value: faults.maintenance,
                        onChanged: (v) => _faults(faults.copyWith(maintenance: v)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton.danger(label: 'Reset demo data', icon: Icons.restart_alt_rounded, loading: _resetting, onPressed: _resetting ? null : _reset),
                const SizedBox(height: AppSpacing.sm),
                const Text(
                  'Demo data is saved on this device, so bookings and stamps survive restarts until you reset.',
                  style: AppText.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
