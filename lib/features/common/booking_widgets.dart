import 'package:flutter/material.dart';

import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../theme/theme.dart';
import '../../widgets/app_icon.dart';

/// Minus, number, plus. Used for guests.
class GuestStepper extends StatelessWidget {
  const GuestStepper({super.key, required this.value, required this.max, required this.onChanged, this.min = 1, this.enabled = true});

  final int value;
  final int min;
  final int max;
  final bool enabled;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        _Round(icon: Icons.remove_rounded, label: 'Fewer guests', onTap: enabled && value > min ? () => onChanged(value - 1) : null),
        Semantics(
          liveRegion: true,
          label: '$value guests',
          excludeSemantics: true,
          child: SizedBox(
            width: 40,
            child: Text('$value', style: AppText.h3, textAlign: TextAlign.center),
          ),
        ),
        _Round(icon: Icons.add_rounded, label: 'More guests', sun: true, onTap: enabled && value < max ? () => onChanged(value + 1) : null),
      ],
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({required this.icon, required this.label, required this.onTap, this.sun = false});

  final IconData icon;
  final String label;
  final VoidCallback? onTap;
  final bool sun;

  @override
  Widget build(BuildContext context) {
    final on = onTap != null;
    return Semantics(
      button: true,
      enabled: on,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: sun && on ? AppColors.sun : AppColors.surface,
        shape: CircleBorder(
          side: BorderSide(color: sun && on ? AppColors.ink : AppColors.line, width: AppSizes.outline),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox.square(
            dimension: AppSizes.tapTarget,
            child: AppIcon(icon, size: AppSizes.iconMd, color: on ? AppColors.ink : AppColors.muted),
          ),
        ),
      ),
    );
  }
}

/// One session to pick: when, a detail line, and a price or note.
class SessionOption extends StatelessWidget {
  const SessionOption({super.key, required this.title, required this.subtitle, required this.trailing, required this.selected, required this.onTap});

  final String title;
  final String subtitle;
  final Widget trailing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.md),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: selected,
          child: DecoratedBox(
            decoration: BoxDecoration(borderRadius: AppRadii.groupR, boxShadow: selected ? AppShadows.pop : AppShadows.none),
            child: Material(
              color: AppColors.surface,
              shape: RoundedRectangleBorder(
                borderRadius: AppRadii.groupR,
                side: BorderSide(color: selected ? AppColors.ink : AppColors.track, width: AppSizes.outline),
              ),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onTap,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                  child: LayoutBuilder(
                    builder: (context, c) => Row(
                      children: <Widget>[
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(title, style: AppText.title),
                              const SizedBox(height: AppSpacing.xxs),
                              Text(subtitle, style: AppText.caption),
                            ],
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        // With large text the price side wraps, so the time keeps its room.
                        ConstrainedBox(
                          constraints: BoxConstraints(maxWidth: c.maxWidth * 0.55),
                          child: trailing,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A bordered marigold note with an icon.
class SunNote extends StatelessWidget {
  const SunNote({super.key, required this.icon, required this.child});

  final IconData icon;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.sunLight,
        borderRadius: AppRadii.mdR,
        border: Border.all(width: AppSizes.outline),
      ),
      child: Row(
        children: <Widget>[
          AppIcon(icon, size: AppSizes.iconMd),
          const SizedBox(width: AppSpacing.md),
          Expanded(child: child),
        ],
      ),
    );
  }
}

/// A session's price with the seats left or the deal under it. Right-aligned at
/// the end of a row; [alignStart] lines it up with text above it on a card.
class SessionPrice extends StatelessWidget {
  const SessionPrice({super.key, required this.slot, required this.basePaise, this.alignStart = false});

  final SlotVm slot;
  final int basePaise;
  final bool alignStart;

  /// "5 seats left", "Deal · 5 seats left", or "Full".
  static String tagFor(SlotVm slot) {
    final left = '${slot.seatsLeft} ${slot.seatsLeft == 1 ? 'seat' : 'seats'} left';
    if (slot.isFull) return 'Full';
    return slot.hasDeal ? 'Deal · $left' : left;
  }

  @override
  Widget build(BuildContext context) {
    final color = slot.isFull
        ? AppColors.danger
        : slot.hasDeal
        ? AppColors.green
        : AppColors.muted;
    return Column(
      crossAxisAlignment: alignStart ? CrossAxisAlignment.start : CrossAxisAlignment.end,
      children: <Widget>[
        Text(Money.format(slot.deal?.dealPricePaise ?? basePaise), style: AppText.price),
        Text(
          tagFor(slot),
          textAlign: alignStart ? TextAlign.start : TextAlign.end,
          style: AppText.caption.copyWith(color: color, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}
