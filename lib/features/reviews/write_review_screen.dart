import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class WriteReviewScreen extends ConsumerWidget {
  const WriteReviewScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Write a review'),
      body: SizedBox.shrink(),
    );
  }
}
