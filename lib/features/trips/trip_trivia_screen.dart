import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class TripTriviaScreen extends ConsumerWidget {
  const TripTriviaScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Trip trivia'),
      body: SizedBox.shrink(),
    );
  }
}
