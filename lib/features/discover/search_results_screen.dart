import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class SearchResultsScreen extends ConsumerWidget {
  const SearchResultsScreen({super.key, this.query});

  final String? query;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(topBar: TopBar(title: 'Search'), body: SizedBox.shrink());
  }
}
