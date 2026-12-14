import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class AdminListingReviewDetailScreen extends ConsumerWidget {
  const AdminListingReviewDetailScreen({super.key, required this.reviewId});

  final String reviewId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Review listing'),
      body: SizedBox.shrink(),
    );
  }
}
