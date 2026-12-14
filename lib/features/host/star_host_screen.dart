import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class StarHostScreen extends ConsumerWidget {
  const StarHostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Star Host'),
      body: SizedBox.shrink(),
    );
  }
}
