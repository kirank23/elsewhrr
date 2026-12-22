import 'package:flutter/material.dart';

import '../../core/extensions/string_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../domain/discovery/rain_plan.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Who can come, how hard it is, what's included and the rules, as rows of
/// icon, heading and a sentence.
class ThingsToKnow extends StatelessWidget {
  const ThingsToKnow({super.key, required this.experience, required this.picked, required this.now, this.onAccessibility});

  final Experience experience;

  /// The session picked on the page: its cancellation deadline is a real date.
  final Slot? picked;
  final DateTime now;

  /// Asks our team: guests can't write to the host before they book.
  final VoidCallback? onAccessibility;

  static const List<String> _access = <String>[
    'step-free access',
    'sign language options',
    'designated sighted guide',
    'no extreme sensory stimuli',
  ];

  @override
  Widget build(BuildContext context) {
    final e = experience;
    final cancel = picked == null
        ? CancellationPolicy.sentence(e.cancellationHours, canCancel: e.allowCancellation, canMove: e.allowDateChange)
        : CancellationPolicy.forSession(picked!.startsAt, e.cancellationHours, now, canCancel: e.allowCancellation, canMove: e.allowDateChange);
    final age = (e.minAge ?? 0) == 0 ? 'Guests of all ages can attend' : 'Guests aged ${e.minAge} and over can attend';
    final level = switch (e.difficulty) {
      DifficultyLevel.easy => 'easy',
      DifficultyLevel.moderate => 'moderate',
      _ => 'challenging',
    };
    final access = <String>[
      for (final a in _access)
        if (e.tags.contains(a)) a[0].toUpperCase() + a.substring(1),
    ];
    String list(List<String> items) => items.join(', ').sentence;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(header: true, child: const Text('Things to know', style: AppText.h2)),
        const SizedBox(height: AppSpacing.lg),
        _Row(icon: Icons.groups_rounded, label: 'Guest requirements', text: '$age, up to ${e.maxGroupSize} guests in total.'),
        _Row(icon: Icons.directions_walk_rounded, label: 'Activity level', text: 'The activity level for this experience is $level.'),
        if (e.inclusions.isNotEmpty) _Row(icon: Icons.check_circle_outline_rounded, label: 'What’s included', text: list(e.inclusions)),
        if (e.whatToBring.isNotEmpty) _Row(icon: Icons.backpack_outlined, label: 'What to bring', text: list(e.whatToBring)),
        if (e.rainPlan case final r? when r.trim().isNotEmpty)
          _Row(
            icon: Icons.umbrella_rounded,
            label: 'If it rains',
            text: switch (RainPlan.explain(r.trim())) {
              (final plan, null) => plan.sentence,
              (final plan, final meaning?) => '${plan.sentence} ${meaning.sentence}',
            },
          ),
        _Row(
          icon: Icons.accessible_rounded,
          label: 'Accessibility',
          text: access.isEmpty ? 'Ask our team for details.' : list(access),
          onTap: access.isEmpty ? onAccessibility : null,
        ),
        _Row(
          icon: Icons.event_busy_outlined,
          label: 'Cancellation policy',
          text: e.allowCancellation ? '$cancel If the host cancels, you get a full refund.' : cancel,
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.text, this.onTap});

  final IconData icon;
  final String label;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final row = Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          AppIcon(icon, size: AppSizes.iconMd, color: AppColors.ink),
          const SizedBox(width: AppSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppText.bodyStrong),
                const SizedBox(height: AppSpacing.xxs),
                Text(text, style: AppText.bodyMuted),
              ],
            ),
          ),
          if (onTap != null) const AppIcon(Icons.chevron_right_rounded, color: AppColors.muted),
        ],
      ),
    );
    return onTap == null ? row : InkWell(onTap: onTap, child: row);
  }
}

/// The checks this host has passed, with their own words on safety.
class SafetyCard extends StatelessWidget {
  const SafetyCard({super.key, required this.experience, required this.host});

  final Experience experience;
  final Host host;

  @override
  Widget build(BuildContext context) {
    bool passed(String step) => host.onboardingSteps[step] ?? false;
    final notes = experience.safetyNotes?.sentence ?? '';
    final solo = experience.soloSafetyNotes?.sentence ?? '';
    final checks = <(IconData, String)>[
      if (passed(OnboardingSteps.id)) (Icons.verified_rounded, 'Verified host'),
      if (passed(OnboardingSteps.trialVisit)) (Icons.handshake_rounded, 'Someone from our team joined a trial visit.'),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (icon, text) in checks) _line(icon, AppColors.green, text),
          if (host.onboardingSteps[OnboardingSteps.sosHelp] ?? true)
            _line(Icons.sos_rounded, AppColors.danger, 'SOS help in the app on the day.'),
          if (solo.isNotEmpty) _note('For women and solo guests', solo, AppColors.violetLight),
          if (notes.isNotEmpty) _note('Good to know', notes, AppColors.bg),
          if (solo.isNotEmpty || notes.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text('Notes written by ${host.displayName}.', style: AppText.caption),
          ],
        ],
      ),
    );
  }

  static Widget _line(IconData icon, Color color, String text) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppIcon(icon, size: AppSizes.iconMd, color: color),
        const SizedBox(width: AppSpacing.md),
        Expanded(child: Text(text, style: AppText.small)),
      ],
    ),
  );

  static Widget _note(String title, String text, Color color) => Container(
    width: double.infinity,
    margin: const EdgeInsets.only(top: AppSpacing.sm),
    padding: const EdgeInsets.all(AppSpacing.md),
    decoration: BoxDecoration(color: color, borderRadius: AppRadii.mdR),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(title, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.xxs),
        Text(text, style: AppText.small),
      ],
    ),
  );
}
