import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class GuessThePlaceScreen extends ConsumerWidget {
  const GuessThePlaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Guess the place'),
      body: SizedBox.shrink(),
    );
  }
}
