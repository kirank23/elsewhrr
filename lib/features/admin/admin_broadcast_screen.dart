import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/routes.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import 'admin_page.dart';

/// Send a "weekend drop" notification to everyone in a city.
class AdminBroadcastScreen extends ConsumerStatefulWidget {
  const AdminBroadcastScreen({super.key});

  @override
  ConsumerState<AdminBroadcastScreen> createState() => _AdminBroadcastScreenState();
}

class _AdminBroadcastScreenState extends ConsumerState<AdminBroadcastScreen> {
  final _title = TextEditingController(text: 'This weekend’s drop is live');
  final _body = TextEditingController(text: 'Fresh sunrise walks, food trails and last-minute deals. Seats are limited.');
  String? _cityId;
  String _link = Routes.deals;
  bool _busy = false;

  static const List<(String, String)> _links = <(String, String)>[
    (Routes.deals, 'Last-minute deals'),
    (Routes.explore, 'Explore'),
    (Routes.plan, 'Plan my weekend'),
    (Routes.passport, 'Passport'),
  ];

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _send(City city) async {
    final ok = await ConfirmDialog.show(context, title: 'Send to everyone in ${city.name}?', message: 'This can’t be unsent.', confirmLabel: 'Send');
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(adminRepositoryProvider).broadcast(cityId: city.id, title: _title.text.trim(), body: _body.text.trim(), deepLink: _link);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (n) => Toast.show(context, 'Sent to $n people in ${city.name}', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final city = cities.where((c) => c.id == _cityId).firstOrNull ?? cities.firstOrNull;
    return AdminPage(
      title: 'Broadcast',
      body: AdminBody(
        children: <Widget>[
          const Text('City', style: AppText.title),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[for (final c in cities) AppChip(label: c.name, selected: c.id == city?.id, onTap: () => setState(() => _cityId = c.id))],
          ),
          const SizedBox(height: AppSpacing.lg),
          AppTextField(label: 'Title', controller: _title, maxLength: 60, onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(label: 'Message', controller: _body, maxLines: 3, minLines: 2, maxLength: 160, onChanged: (_) => setState(() {})),
          const SizedBox(height: AppSpacing.sm),
          const Text('Opens', style: AppText.title),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[for (final (r, label) in _links) AppChip(label: label, selected: _link == r, onTap: () => setState(() => _link = r))],
          ),
          const SizedBox(height: AppSpacing.xl),
          const Text('Preview', style: AppText.overline),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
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
          const SizedBox(height: AppSpacing.xl),
          AppButton(
            label: city == null ? 'Send' : 'Send to ${city.name}',
            icon: Icons.campaign_rounded,
            loading: _busy,
            onPressed: city == null || _busy || _title.text.trim().isEmpty || _body.text.trim().isEmpty ? null : () => _send(city),
          ),
        ],
      ),
    );
  }
}
