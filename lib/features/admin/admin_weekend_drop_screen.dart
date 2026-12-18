import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/broadcast/weekend_drop_rules.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import '../common/customer_providers.dart';
import 'admin_page.dart';

/// Weekend drop: the Friday deal alert, only for people who opted in, and
/// never between 9 pm and 9 am.
class AdminWeekendDropScreen extends ConsumerStatefulWidget {
  const AdminWeekendDropScreen({super.key});

  @override
  ConsumerState<AdminWeekendDropScreen> createState() => _AdminWeekendDropScreenState();
}

class _AdminWeekendDropScreenState extends ConsumerState<AdminWeekendDropScreen> {
  final _title = TextEditingController(text: 'Weekend drops are live');
  final _body = TextEditingController(text: 'Fresh sunrise walks, food trails and last-minute deals this weekend. Seats are limited.');
  String? _cityId;
  final Set<String> _categories = <String>{};
  bool _skipRecent = false;
  String _link = Routes.deals;

  /// Null means "now".
  DateTime? _sendAt;
  bool _timePicked = false;
  bool _busy = false;
  int? _reach;
  int _reachAsk = 0;

  static const List<(String, String)> _links = <(String, String)>[(Routes.deals, 'Deals screen'), (Routes.explore, 'Home'), (Routes.plan, 'Plan my weekend')];

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  WeekendDropDraft _draft(City city) => WeekendDropDraft(
    cityId: city.id,
    title: _title.text,
    body: _body.text,
    deepLink: _link,
    categoryIds: _categories.toList(),
    skipRecentBookers: _skipRecent,
  );

  Future<void> _countReach(City city) async {
    final ask = ++_reachAsk;
    final r = await ref.read(adminRepositoryProvider).weekendDropReach(_draft(city));
    if (!mounted || ask != _reachAsk) return;
    setState(() => _reach = r.valueOrNull);
  }

  void _audience(City city, VoidCallback change) {
    setState(change);
    _countReach(city);
  }

  Future<void> _schedule(City city, DateTime? at) async {
    final now = ref.read(clockProvider).now();
    final when = at ?? now;
    final ok = await ConfirmDialog.show(
      context,
      title: at == null ? 'Send now?' : 'Schedule for ${at.dayTime}?',
      message: 'Goes to about ${_reach ?? 0} people in ${city.name} who turned deal alerts on. It can’t be unsent.',
      confirmLabel: at == null ? 'Send' : 'Schedule',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(adminRepositoryProvider).scheduleWeekendDrop(_draft(city), when);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (d) => Toast.show(context, d.sentAt != null ? 'Sent to ${d.recipients ?? 0} people' : 'Scheduled for ${d.sendAt.dayTime}', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
    await _countReach(city);
  }

  @override
  Widget build(BuildContext context) {
    final now = ref.watch(clockProvider).now();
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final drops = ref.watch(weekendDropsProvider);
    final city = cities.where((c) => c.id == _cityId).firstOrNull ?? cities.firstOrNull;
    if (city != null && _reach == null && _reachAsk == 0) WidgetsBinding.instance.addPostFrameCallback((_) => _countReach(city));

    final quiet = WeekendDropRules.isQuiet(now);
    final times = WeekendDropRules.sendTimes(now);
    if (!_timePicked) _sendAt = quiet ? times.firstOrNull : null;
    final ready = city != null && _title.text.trim().isNotEmpty && _body.text.trim().isNotEmpty && !_busy && (_sendAt != null || !quiet);

    final compose = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text('Compose', style: AppText.h2),
          const SizedBox(height: AppSpacing.md),
          const Text('Who gets it', style: AppText.bodyStrong),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final c in cities)
                AppChip(
                  label: c.name,
                  selected: c.id == city?.id,
                  onTap: () => _audience(c, () {
                    _cityId = c.id;
                  }),
                ),
              const AppChip(label: 'Opted in to deals', selected: true, icon: Icons.lock_outline_rounded),
              AppChip(
                label: 'No booking in the last 14 days',
                selected: _skipRecent,
                onTap: city == null ? null : () => _audience(city, () => _skipRecent = !_skipRecent),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text('Interested in (optional)', style: AppText.caption.copyWith(color: AppColors.inkSoft)),
          const SizedBox(height: AppSpacing.xs),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final c in categories)
                AppChip(
                  label: c.name,
                  selected: _categories.contains(c.id),
                  onTap: city == null ? null : () => _audience(city, () => _categories.contains(c.id) ? _categories.remove(c.id) : _categories.add(c.id)),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          Text.rich(
            TextSpan(
              style: AppText.small,
              children: <InlineSpan>[
                const TextSpan(text: 'Reaches about '),
                TextSpan(
                  text: _reach == null ? '…' : '${Money.groupIndian(_reach!)} ${_reach == 1 ? 'person' : 'people'}',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const TextSpan(text: '. People who turned off deal alerts are never included, and nobody gets more than one deal alert a day.'),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          const Text('Channel', style: AppText.bodyStrong),
          const SizedBox(height: AppSpacing.xxs),
          const Text('Push notification. WhatsApp and SMS need a registered template first.', style: AppText.small),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(label: 'Title', controller: _title, maxLength: 60, onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Message', controller: _body, maxLines: 3, minLines: 2, maxLength: 180, onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.md),
          const Text('Send at', style: AppText.bodyStrong),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              if (!quiet)
                AppChip(
                  label: 'Now',
                  selected: _sendAt == null,
                  onTap: () => setState(() {
                    _timePicked = true;
                    _sendAt = null;
                  }),
                ),
              for (final t in times)
                AppChip(
                  label: t.dayTime,
                  selected: _sendAt == t,
                  onTap: () => setState(() {
                    _timePicked = true;
                    _sendAt = t;
                  }),
                ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Opens', style: AppText.bodyStrong),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[for (final (r, label) in _links) AppChip(label: label, selected: _link == r, onTap: () => setState(() => _link = r))],
          ),
          const SizedBox(height: AppSpacing.md),
          Text('Marketing messages are never sent between 9 pm and 9 am${quiet ? ', so it’s scheduled times only right now' : ''}.', style: AppText.caption),
          const SizedBox(height: AppSpacing.md),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              AppButton(
                label: _sendAt == null ? 'Send now' : 'Schedule',
                expand: false,
                loading: _busy,
                onPressed: ready ? () => _schedule(city, _sendAt) : null,
              ),
              AppButton.secondary(
                label: 'Send a test to me',
                expand: false,
                onPressed: city == null
                    ? null
                    : () => adminAction(context, () => ref.read(adminRepositoryProvider).sendWeekendDropTest(_draft(city)), 'Test sent to your notifications'),
              ),
            ],
          ),
        ],
      ),
    );

    final preview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const Text('Preview', style: AppText.bodyStrong),
        const SizedBox(height: AppSpacing.sm),
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: const BoxDecoration(color: AppColors.ink, borderRadius: AppRadii.cardR),
          child: AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.sun, borderRadius: AppRadii.smR),
                  child: const Icon(Icons.explore_rounded, color: AppColors.ink),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(_title.text.isEmpty ? 'Title' : _title.text, style: AppText.bodyStrong),
                      Text(_body.text.isEmpty ? 'Message' : _body.text, style: AppText.small),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );

    final list = drops.value ?? const <WeekendDropVm>[];
    final queued = list.where((d) => d.drop.sentAt == null).toList();
    final sent = list.where((d) => d.drop.sentAt != null).toList();

    return AdminPage(
      title: 'Weekend drop',
      subtitle: 'Send the Friday deals to people who asked for them',
      body: AdminBody(
        children: <Widget>[
          LayoutBuilder(
            builder: (context, c) => c.maxWidth >= 900
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(child: compose),
                      const SizedBox(width: AppSpacing.lg),
                      SizedBox(width: 340, child: preview),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      preview,
                      const SizedBox(height: AppSpacing.lg),
                      compose,
                    ],
                  ),
          ),
          if (queued.isNotEmpty) ...<Widget>[
            const AdminSection(title: 'Scheduled'),
            AdminTable(
              columns: const <AdminColumn>[AdminColumn('Goes out'), AdminColumn('Message', flex: 4), AdminColumn('', flex: 2)],
              rows: <List<Widget>>[
                for (final d in queued)
                  <Widget>[
                    AdminCell(d.drop.sendAt.dayTime, strong: true),
                    AdminCell(d.drop.title, sub: d.drop.body),
                    AppButton.secondary(
                      label: 'Cancel',
                      expand: false,
                      size: AppButtonSize.small,
                      onPressed: () => adminAction(context, () => ref.read(adminRepositoryProvider).cancelWeekendDrop(d.drop.id), 'Cancelled'),
                    ),
                  ],
              ],
            ),
          ],
          const AdminSection(title: 'Sent before'),
          if (sent.isEmpty)
            const Text('Nothing sent yet.', style: AppText.smallMuted)
          else
            AdminTable(
              columns: const <AdminColumn>[
                AdminColumn('Sent'),
                AdminColumn('Message', flex: 4),
                AdminColumn('Channel'),
                AdminColumn('Reached', numeric: true),
                AdminColumn('Opened', numeric: true),
              ],
              rows: <List<Widget>>[
                for (final d in sent)
                  <Widget>[
                    AdminCell(d.drop.sentAt!.dayTime),
                    AdminCell(d.drop.title),
                    const AdminCell('Push'),
                    AdminCell(Money.groupIndian(d.drop.recipients ?? 0)),
                    AdminCell(d.opened == null || (d.drop.recipients ?? 0) == 0 ? '—' : '${(d.opened! * 100 / d.drop.recipients!).round()}%'),
                  ],
              ],
            ),
        ],
      ),
    );
  }
}
