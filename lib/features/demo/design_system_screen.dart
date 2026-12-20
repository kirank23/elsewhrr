import 'package:flutter/material.dart';

import '../../app/routes.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../passport/domain/area_progress.dart';
import '../passport/ui/prize_badge.dart';
import '../passport/ui/tier_up.dart';

/// Every shared widget on one page, selected and unselected. Debug only.
class DesignSystemScreen extends StatefulWidget {
  const DesignSystemScreen({super.key});

  @override
  State<DesignSystemScreen> createState() => _DesignSystemScreenState();
}

class _DesignSystemScreenState extends State<DesignSystemScreen> {
  bool _on = true;
  int _tab = 0;
  int _chip = 0;
  int _rating = 4;
  final _search = TextEditingController();

  static const List<(String, Color)> _colors = <(String, Color)>[
    ('ink', AppColors.ink),
    ('sun', AppColors.sun),
    ('sky', AppColors.sky),
    ('coral', AppColors.coral),
    ('green', AppColors.green),
    ('violet', AppColors.violet),
    ('royal', AppColors.royal),
    ('danger', AppColors.danger),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _tapped(String what) => Toast.show(context, '$what tapped');

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      topBar: const TopBar(title: 'Design system', kicker: 'Debug only', fallbackRoute: Routes.demo),
      bottomBar: AppButton(label: 'Pay ₹2,877', variant: AppButtonVariant.sun, onPressed: () => _tapped('Pay')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _Section('Colours', <Widget>[for (final (name, c) in _colors) StatusPill(label: name, color: c)]),
                const _Section('Type', <Widget>[
                  Text('Display', style: AppText.display),
                  Text('Heading 1', style: AppText.h1),
                  Text('Heading 2', style: AppText.h2),
                  Text('Heading 3', style: AppText.h3),
                  Text('Body text', style: AppText.body),
                  Text('Caption', style: AppText.caption),
                ]),
                const _Section('Highlight and stickers', <Widget>[
                  HighlightText('Where to this weekend?', highlight: 'weekend?', style: AppText.h2, header: false),
                  Sticker('3 seats left'),
                  Sticker('20% off', color: AppColors.coral, angle: AppTilt.stickerAlt),
                  Sticker('Free to join', color: AppColors.greenLight, icon: Icons.check_rounded),
                ]),
                _Section('Buttons', <Widget>[
                  AppButton(label: 'Primary', onPressed: () => _tapped('Primary')),
                  AppButton(label: 'Marigold', variant: AppButtonVariant.sun, onPressed: () => _tapped('Marigold')),
                  AppButton(label: 'Write it for me', variant: AppButtonVariant.violet, icon: Icons.auto_awesome, onPressed: () => _tapped('Violet')),
                  AppButton.secondary(label: 'Secondary', onPressed: () => _tapped('Secondary')),
                  AppButton.danger(label: 'Danger', onPressed: () => _tapped('Danger')),
                  AppButton.ghost(label: 'Ghost', onPressed: () => _tapped('Ghost')),
                  const AppButton(label: 'Disabled', onPressed: null),
                ]),
                _Section('Chips, tabs and switch', <Widget>[
                  for (final (i, label) in const <String>['Tonight', 'Tomorrow', 'Weekend'].indexed)
                    AppChip(label: label, selected: _chip == i, onTap: () => setState(() => _chip = i)),
                  SegmentedTabs<int>(selected: _tab, onChanged: (v) => setState(() => _tab = v), tabs: const <(int, String)>[(0, 'Upcoming'), (1, 'Past')]),
                  AppSwitch(value: _on, onChanged: (v) => setState(() => _on = v)),
                  AppSwitch(value: !_on, onChanged: (v) => setState(() => _on = !v)),
                ]),
                _Section('Cards', <Widget>[
                  const AppCard(child: Text('Quiet card', style: AppText.title)),
                  AppCard(
                    pop: true,
                    onTap: () => _tapped('Pop card'),
                    child: const Text('Pop card', style: AppText.title),
                  ),
                  const TicketCard(
                    main: Text('MONSOON20', style: AppText.h3),
                    stub: Text('Copy', style: AppText.button),
                  ),
                  DashedAddButton(label: 'Add a slot', onTap: () => _tapped('Add a slot')),
                  const InfoNote('Payments are handled by our payment partner.', icon: Icons.lock_rounded),
                  const StatTile(label: 'Trips', value: '12'),
                ]),
                _Section('Rows and shortcuts', <Widget>[
                  SettingsGroup(
                    children: <Widget>[
                      SettingsRow(title: 'Payments', icon: Icons.receipt_long_rounded, onTap: () => _tapped('Payments')),
                      SettingsRow(title: 'Selected', selected: true, onTap: () => _tapped('Selected')),
                      ToggleRow(title: 'Trip reminders', icon: Icons.event_rounded, value: _on, onChanged: (v) => setState(() => _on = v)),
                    ],
                  ),
                  ShortcutGrid(
                    items: <Shortcut>[
                      Shortcut(label: 'Calendar', icon: Icons.calendar_month_rounded, onTap: () => _tapped('Calendar')),
                      Shortcut(label: 'Fill seats', icon: Icons.local_offer_rounded, color: AppColors.coral, onTap: () => _tapped('Fill seats')),
                    ],
                  ),
                ]),
                _Section('Progress, rating and stamps', <Widget>[
                  const ProgressBar(value: 0.6, semanticLabel: '60%'),
                  const StepBar(done: 2, total: 5),
                  RatingStars(rating: _rating.toDouble(), size: AppSizes.iconXl, onChanged: (v) => setState(() => _rating = v)),
                  const PrizeBadge(Tier.bronze, size: 96),
                  const PrizeBadge(Tier.silver, size: 96),
                  const PrizeBadge(Tier.gold, size: 96),
                  const PrizeBadge(Tier.gold, size: 96, earned: false),
                  const GoldStamp(area: 'Ghatkopar', city: 'Mumbai', year: 2026, quests: 10, size: 140),
                  const Avatar(name: 'Asha Rao', ring: true),
                  const AvatarStack(names: <String>['Asha', 'Dev', 'Meera', 'Kabir', 'Zoya', 'Om']),
                ]),
                _Section('Inputs', <Widget>[SearchField(controller: _search, hint: 'Search experiences', onChanged: (_) {})]),
                const _Section('States', <Widget>[
                  EmptyState(compact: true, icon: Icons.luggage_rounded, sticker: 'Your first one?', title: 'No trips yet', message: 'Book something offbeat.'),
                  SkeletonText(lines: 3),
                ]),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.title, this.children);

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: AppText.h3),
          const SizedBox(height: AppSpacing.md),
          Wrap(spacing: AppSpacing.md, runSpacing: AppSpacing.md, crossAxisAlignment: WrapCrossAlignment.center, children: children),
        ],
      ),
    );
  }
}
