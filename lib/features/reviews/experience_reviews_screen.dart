import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class ExperienceReviewsScreen extends ConsumerWidget {
  const ExperienceReviewsScreen({super.key, required this.slug});

  final String slug;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Reviews'),
      body: SizedBox.shrink(),
    );
  }
}
