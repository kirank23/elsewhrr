import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class CommissionFeesScreen extends ConsumerWidget {
  const CommissionFeesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Commission and fees'),
      body: SizedBox.shrink(),
    );
  }
}
