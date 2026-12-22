import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/experience_tile.dart';

class LastMinuteDealsScreen extends ConsumerStatefulWidget {
  const LastMinuteDealsScreen({super.key});

  @override
  ConsumerState<LastMinuteDealsScreen> createState() => _LastMinuteDealsScreenState();
}

class _LastMinuteDealsScreenState extends ConsumerState<LastMinuteDealsScreen> {
  DealWindow _window = DealWindow.tonight;

  @override
  Widget build(BuildContext context) {
    final deals = ref.watch(dealsProvider(_window));
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.explore),
      topBar: const TopBar(title: 'Last-minute deals', subtitle: 'Real seats, real discounts. Hosts fill empty spots.'),
      body: Column(
        children: <Widget>[
          ChipRow(
            children: <Widget>[
              for (final (w, label) in <(DealWindow, String)>[
                (DealWindow.tonight, 'Tonight'),
                (DealWindow.tomorrow, 'Tomorrow'),
                (DealWindow.weekend, 'This weekend'),
              ])
                AppChip(label: label, selected: _window == w, onTap: () => setState(() => _window = w)),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Expanded(
            child: AsyncView<List<ExperienceCardVm>>(
              value: deals,
              onRetry: () => ref.invalidate(dealsProvider(_window)),
              skeleton: ExperienceGrid.skeleton(context),
              isEmpty: (l) => l.isEmpty,
              empty: EmptyState(
                icon: Icons.local_offer_outlined,
                title:
                    'No deals ${_window == DealWindow.tonight
                        ? 'tonight'
                        : _window == DealWindow.tomorrow
                        ? 'tomorrow'
                        : 'this weekend'}',
                actionLabel: 'Browse everything',
                onAction: () => context.push(Routes.search()),
                message: 'Save experiences to your wishlist and we’ll tell you when one drops in price.',
              ),
              builder: (context, list) => ExperienceGrid(items: list, scope: 'deal-${_window.name}', bottomPadding: AppSpacing.navClearance),
            ),
          ),
        ],
      ),
    );
  }
}
