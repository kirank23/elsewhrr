import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class StoryCardsScreen extends ConsumerWidget {
  const StoryCardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Story cards'),
      body: SizedBox.shrink(),
    );
  }
}
