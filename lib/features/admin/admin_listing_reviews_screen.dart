import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class AdminListingReviewsScreen extends ConsumerWidget {
  const AdminListingReviewsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Listing reviews'),
      body: SizedBox.shrink(),
    );
  }
}
