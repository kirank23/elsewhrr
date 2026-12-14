import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class ListingEditorScreen extends ConsumerWidget {
  const ListingEditorScreen({super.key, this.experienceId});

  final String? experienceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Listing'),
      body: SizedBox.shrink(),
    );
  }
}
