import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class BadgeCelebrationScreen extends ConsumerWidget {
  const BadgeCelebrationScreen({super.key, required this.badgeId});

  final String badgeId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Badge earned'),
      body: SizedBox.shrink(),
    );
  }
}
