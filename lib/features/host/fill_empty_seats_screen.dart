import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class FillEmptySeatsScreen extends ConsumerWidget {
  const FillEmptySeatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Fill empty seats'),
      body: SizedBox.shrink(),
    );
  }
}
