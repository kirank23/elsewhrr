import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class LevelsStreakScreen extends ConsumerWidget {
  const LevelsStreakScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Levels and streak'),
      body: SizedBox.shrink(),
    );
  }
}
