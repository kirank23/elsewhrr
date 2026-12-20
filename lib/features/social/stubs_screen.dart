import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/motion/ticket_tear.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

final stubConnectionsProvider = StreamProvider<List<StubConnection>>(
    (ref) => ref.watch(stubRepositoryProvider).watchConnections());
final stubSessionsProvider = StreamProvider<List<StubSession>>(
    (ref) => ref.watch(stubRepositoryProvider).watchEligibleSessions());

class StubsScreen extends ConsumerWidget {
  const StubsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final connections = ref.watch(stubConnectionsProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Stubs', fallbackRoute: Routes.profile),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md,
            AppSpacing.page, AppSpacing.navClearance),
        children: <Widget>[
          const Text(
              'Swap ticket stubs with people you met. Only first name, avatar and this experience are shared.',
              style: AppText.bodyMuted),
          const SizedBox(height: AppSpacing.lg),
          AppButton(
              label: 'Swap a stub',
              leading: const MovingIcon(Icons.qr_code_scanner_rounded),
              onPressed: () => _chooseSession(context)),
          const SizedBox(height: AppSpacing.xl),
          const Text('Collected stubs', style: AppText.h2),
          const SizedBox(height: AppSpacing.md),
          connections.when(
            loading: () => const SkeletonList(count: 2),
            error: (_, _) => const EmptyState(
                title: 'Couldn’t load stubs',
                message: 'Try again in a moment.'),
            data: (items) => items.isEmpty
                ? const EmptyState(
                    icon: Icons.confirmation_number_outlined,
                    title: 'No stubs yet',
                    message:
                        'After a session, swap tickets with someone from your group.')
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: AppSpacing.md,
                            mainAxisSpacing: AppSpacing.md,
                            childAspectRatio: .78),
                    itemCount: items.length,
                    itemBuilder: (_, i) => _StubCard(connection: items[i]),
                  ),
          ),
        ],
      ),
    );
  }

  Future<void> _chooseSession(BuildContext context) async {
    final selected = await showModalBottomSheet<StubSession>(
      context: context,
      builder: (context) => Consumer(builder: (context, ref, _) {
        final sessions = ref.watch(stubSessionsProvider);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.page),
            child: sessions.when(
              loading: () => const SizedBox(
                  height: 120,
                  child: Center(child: CircularProgressIndicator())),
              error: (_, _) => const EmptyState(
                  title: 'No recent sessions',
                  message:
                      'Only attended sessions from the last 48 hours can be swapped.'),
              data: (items) => items.isEmpty
                  ? const EmptyState(
                      title: 'No recent sessions',
                      message:
                          'Only attended sessions from the last 48 hours can be swapped.')
                  : Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: <Widget>[
                          const Text('Choose an experience', style: AppText.h2),
                          const SizedBox(height: AppSpacing.md),
                          for (final item in items)
                            SettingsRow(
                                title: item.experienceName,
                                subtitle: item.endsAt.dayMonth,
                                icon: Icons.confirmation_number_outlined,
                                onTap: () => Navigator.pop(context, item)),
                        ]),
            ),
          ),
        );
      }),
    );
    if (selected != null && context.mounted) {
      unawaited(context.push(Routes.stubSwap(selected.id)));
    }
  }
}

class StubSwapScreen extends ConsumerStatefulWidget {
  const StubSwapScreen({super.key, required this.sessionId});
  final String sessionId;

  @override
  ConsumerState<StubSwapScreen> createState() => _StubSwapScreenState();
}

class _StubSwapScreenState extends ConsumerState<StubSwapScreen> {
  StubToken? _token;
  String? _error;
  bool _busy = false;
  bool _refreshing = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _refresh();
    _timer = Timer.periodic(
        const Duration(seconds: 1), (_) => mounted ? setState(() {}) : null);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _refresh() async {
    if (_refreshing) return;
    _refreshing = true;
    await ref.read(stubRepositoryProvider).processPending();
    final result =
        await ref.read(stubRepositoryProvider).issueToken(widget.sessionId);
    _refreshing = false;
    if (!mounted) return;
    result.fold(
        (token) => setState(() {
              _token = token;
              _error = null;
            }),
        (failure) => setState(() => _error = failure.message));
  }

  Future<void> _scan(String value) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ref.read(stubRepositoryProvider).swap(value);
    if (!mounted) return;
    result.fold((outcome) {
      setState(() => _busy = false);
      if (outcome.queued) {
        Toast.show(
            context, 'Scan saved. We’ll confirm it when you’re back online.');
      } else {
        _showSuccess(outcome.connection);
      }
    },
        (failure) => setState(() {
              _busy = false;
              _error = failure.message;
            }));
  }

  void _showSuccess(StubConnection? connection) {
    if (connection == null) return;
    showDialog<void>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Stubs swapped'),
        content: TicketTear(
            reverse: true,
            child: Text(
                'You and ${connection.otherName} swapped stubs at ${connection.experienceName}.',
                style: AppText.body)),
        actions: <Widget>[
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Done'))
        ],
      ),
    );
  }

  Future<void> _openScanner() async {
    final value = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => SizedBox(
          height: 520,
          child: MobileScanner(onDetect: (capture) {
            final raw = capture.barcodes.firstOrNull?.rawValue;
            if (raw != null) Navigator.of(context).pop(raw);
          })),
    );
    if (value != null) unawaited(_scan(value));
  }

  @override
  Widget build(BuildContext context) {
    final expired = _token == null || _token!.isExpired(DateTime.now());
    if (expired && !_busy && _token != null) unawaited(_refresh());
    return AppScaffold(
      topBar: const TopBar(title: 'Swap stubs', fallbackRoute: Routes.stubs),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md,
            AppSpacing.page, AppSpacing.navClearance),
        children: <Widget>[
          const HighlightText('Your ticket stub',
              highlight: 'ticket',
              highlighted: true,
              textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.xs),
          const Text(
              'Show this to someone from the same session, or scan theirs.',
              style: AppText.bodyMuted,
              textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.lg),
          if (_token != null)
            QrCard(
                data: _token!.value,
                title: 'Your stub',
                caption:
                    'Refreshes in ${_token!.expiresAt.difference(DateTime.now()).inSeconds.clamp(0, 300)}s',
                tag: 'Stub')
          else
            const Center(child: CircularProgressIndicator()),
          if (_error != null) ...<Widget>[
            const SizedBox(height: AppSpacing.md),
            Text(_error!,
                style: AppText.body.copyWith(color: AppColors.danger),
                textAlign: TextAlign.center),
          ],
          const SizedBox(height: AppSpacing.lg),
          AppButton(
              label: _busy ? 'Checking…' : 'Scan a stub',
              leading: const MovingIcon(Icons.qr_code_scanner_rounded),
              onPressed: _busy ? null : _openScanner),
          const SizedBox(height: AppSpacing.sm),
          AppButton.secondary(label: 'Refresh stub', onPressed: _refresh),
        ],
      ),
    );
  }
}

class _StubCard extends StatelessWidget {
  const _StubCard({required this.connection});
  final StubConnection connection;

  @override
  Widget build(BuildContext context) => AppCard(
        color: AppColors.sunLight,
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Avatar(
                  name: connection.otherName,
                  url: connection.otherAvatarUrl,
                  size: AppSizes.avatarMd),
              const SizedBox(height: AppSpacing.sm),
              Text(connection.otherName, style: AppText.title),
              Text(connection.experienceName,
                  style: AppText.small,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis),
              const SizedBox(height: AppSpacing.xs),
              Text(connection.metAt.dayMonth, style: AppText.caption),
            ]),
      );
}
