import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class AdminQuestBuilderScreen extends ConsumerWidget {
  const AdminQuestBuilderScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Quest builder'),
      body: SizedBox.shrink(),
    );
  }
}
