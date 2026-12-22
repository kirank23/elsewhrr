import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../domain/discovery/ranking.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// What people see first: the ranking weights behind Home and See all.
class AdminHomeRankingScreen extends ConsumerStatefulWidget {
  const AdminHomeRankingScreen({super.key});

  @override
  ConsumerState<AdminHomeRankingScreen> createState() => _AdminHomeRankingScreenState();
}

class _AdminHomeRankingScreenState extends ConsumerState<AdminHomeRankingScreen> {
  RankingWeights? _draft;
  bool _busy = false;

  Future<void> _save(RankingWeights w) async {
    setState(() => _busy = true);
    final ok = await adminAction(context, () => ref.read(adminRepositoryProvider).saveRankingWeights(w), 'Weights saved');
    if (!mounted) return;
    setState(() {
      _busy = false;
      if (ok) _draft = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(homeRankingProvider);
    return AdminPage(
      title: 'Home and ranking',
      subtitle: 'What people see first',
      body: AsyncView<HomeRankingVm>(
        value: vm,
        onRetry: () => ref.invalidate(homeRankingProvider),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, v) {
          final w = _draft ?? v.weights;
          final changed = w != v.weights;
          return AdminBody(
            children: <Widget>[
              const AdminSection(title: 'Ranking weights', note: 'Change one at a time and compare bookings per 100 visits.'),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    for (final (key, label) in RankingWeights.labels)
                      _WeightRow(
                        label: label,
                        value: w[key],
                        changed: (w[key] - v.weights[key]).abs() > 1e-9,
                        onChanged: _busy ? null : (x) => setState(() => _draft = w.withValue(key, (x * 20).round() / 20)),
                      ),
                    const SizedBox(height: AppSpacing.md),
                    Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: AppSpacing.md,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        Text(
                          'Base weights add up to ${w.baseTotal.toStringAsFixed(2)}${(w.baseTotal - 1).abs() < 0.001 ? ' (balanced)' : ''}'
                          '${v.savedAt == null ? ' · defaults' : ' · saved ${v.savedAt!.dayTime}'}',
                          style: AppText.caption,
                        ),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.sm,
                          children: <Widget>[
                            AppButton.secondary(
                              label: 'Reset to defaults',
                              expand: false,
                              size: AppButtonSize.small,
                              onPressed: _busy || w == RankingWeights.defaults ? null : () => setState(() => _draft = RankingWeights.defaults),
                            ),
                            AppButton(
                              label: 'Save weights',
                              expand: false,
                              size: AppButtonSize.small,
                              loading: _busy,
                              onPressed: changed && !_busy ? () => _save(w) : null,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _WeightRow extends StatelessWidget {
  const _WeightRow({required this.label, required this.value, required this.changed, required this.onChanged});

  final String label;
  final double value;
  final bool changed;
  final ValueChanged<double>? onChanged;

  @override
  Widget build(BuildContext context) {
    final slider = SizedBox(
      width: 220,
      child: Slider(
        value: value.clamp(0, RankingWeights.max),
        max: RankingWeights.max,
        divisions: 10,
        label: value.toStringAsFixed(2),
        semanticFormatterCallback: (v) => '$label ${v.toStringAsFixed(2)}',
        onChanged: onChanged,
      ),
    );
    final number = SizedBox(
      width: 48,
      child: Text(
        value.toStringAsFixed(2),
        textAlign: TextAlign.right,
        style: AppText.bodyStrong.copyWith(color: changed ? AppColors.royal : AppColors.ink),
      ),
    );
    return Container(
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: AppColors.divider)),
      ),
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxs),
      child: LayoutBuilder(
        builder: (context, c) => c.maxWidth >= 560
            ? Row(
                children: <Widget>[
                  Expanded(child: Text(label, style: AppText.body)),
                  slider,
                  number,
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Text(label, style: AppText.body),
                  ),
                  Row(
                    children: <Widget>[
                      Expanded(child: slider),
                      number,
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}
