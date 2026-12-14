import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class DemoControlsScreen extends ConsumerWidget {
  const DemoControlsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Demo controls'),
      body: SizedBox.shrink(),
    );
  }
}
