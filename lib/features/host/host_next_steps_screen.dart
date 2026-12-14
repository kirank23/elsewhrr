import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class HostNextStepsScreen extends ConsumerWidget {
  const HostNextStepsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Next steps'),
      body: SizedBox.shrink(),
    );
  }
}
