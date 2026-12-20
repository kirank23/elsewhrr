import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../domain/discovery/rain_plan.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/travel.dart';
import 'meeting_map.dart';

/// Everything a guest checks before paying, in one place near the top.
class BeforeYouBook extends StatelessWidget {
  const BeforeYouBook({super.key, required this.experience, required this.city, required this.picked, required this.now});

  final Experience experience;
  final City city;

  /// The session picked on the page: its cancellation deadline is a real date.
  final Slot? picked;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final e = experience;
    final near = nearestStation(e, city);
    final placed = hasMeetingPosition(e, city);
    final rain = e.rainPlan == null ? null : RainPlan.explain(e.rainPlan!);
    final cancel = picked == null
        ? CancellationPolicy.sentence(e.cancellationHours, canCancel: e.allowCancellation, canMove: e.allowDateChange)
        : CancellationPolicy.forSession(picked!.startsAt, e.cancellationHours, now, canCancel: e.allowCancellation, canMove: e.allowDateChange);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(header: true, child: const Text('Before you book', style: AppText.h3)),
        const SizedBox(height: AppSpacing.md),
        Container(
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: AppRadii.cardR,
            border: Border.all(color: AppColors.line, width: AppSizes.outline),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (near case (final s, final km)) MeetingMap(lat: e.meetingLat, lng: e.meetingLng, station: s, stationKm: km),
              _Row(
                icon: Icons.place_rounded,
                label: 'Meeting point',
                text: e.meetingPointName,
                note: near == null ? null : MeetingMap.caption(near.$1, e.meetingLat, e.meetingLng, near.$2),
                action: placed
                    ? InkWell(
                        onTap: () => launchUrl(Uri.parse('https://www.google.com/maps/search/?api=1&query=${e.meetingLat},${e.meetingLng}')),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: AppSizes.tapTarget, minWidth: AppSizes.tapTarget),
                          child: const Align(
                            alignment: Alignment.centerLeft,
                            widthFactor: 1,
                            heightFactor: 1,
                            child: Text('Open maps', style: AppText.link),
                          ),
                        ),
                      )
                    : null,
              ),
              if (e.inclusions.isNotEmpty) _Row(icon: Icons.check_circle_rounded, label: 'What’s included', items: e.inclusions),
              if (e.whatToBring.isNotEmpty) _Row(icon: Icons.backpack_rounded, label: 'What to bring', items: e.whatToBring),
              _Row(icon: Icons.cake_rounded, label: 'Age', text: (e.minAge ?? 0) == 0 ? 'All ages' : '${e.minAge} and over'),
              if (rain case (final plan, final meaning)) _Row(icon: Icons.umbrella_rounded, label: 'If it rains', text: plan, note: meaning),
              _Row(
                icon: Icons.event_available_rounded,
                label: 'Cancellation',
                text: cancel,
                note: 'If the host cancels, you get a full refund plus ${Money.format(20000)} in credits.',
                last: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, this.text, this.items = const <String>[], this.note, this.action, this.last = false});

  final IconData icon;
  final String label;
  final String? text;
  final List<String> items;
  final String? note;
  final Widget? action;
  final bool last;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: last
          ? null
          : const BoxDecoration(
              border: Border(bottom: BorderSide(color: AppColors.line)),
            ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: AppSizes.iconMd, color: AppColors.ink),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(label, style: AppText.caption),
                if (text != null) Text(text!, style: AppText.bodyStrong),
                for (final i in items)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xxs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        const Text('•  ', style: AppText.small),
                        Expanded(child: Text(i, style: AppText.small)),
                      ],
                    ),
                  ),
                if (note != null) Text(note!, style: AppText.smallMuted),
                ?action,
              ],
            ),
          ),
        ],
      ),
    );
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
    final notes = experience.safetyNotes?.trim() ?? '';
    final solo = experience.soloSafetyNotes?.trim() ?? '';
    final checks = <(IconData, String)>[
      if (passed(OnboardingSteps.id)) (Icons.badge_rounded, 'ID checked by our team'),
      if (passed(OnboardingSteps.trialVisit)) (Icons.verified_rounded, 'Someone from our team joined a trial visit'),
    ];
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final (icon, text) in checks) _line(icon, AppColors.green, text),
          _line(Icons.sos_rounded, AppColors.danger, 'SOS help in the app on the day'),
          if (solo.isNotEmpty) _note('For women and solo guests', solo, AppColors.violetLight),
          if (notes.isNotEmpty) _note('Good to know', notes, AppColors.bg),
          if (solo.isNotEmpty || notes.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Text('Notes written by ${host.displayName}', style: AppText.caption),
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
        Icon(icon, size: AppSizes.iconMd, color: color),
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
