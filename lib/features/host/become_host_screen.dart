import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class BecomeHostScreen extends ConsumerWidget {
  const BecomeHostScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Become a host'),
      body: SizedBox.shrink(),
    );
  }
}
