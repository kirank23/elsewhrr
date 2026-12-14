import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class NeighbourhoodMapScreen extends ConsumerWidget {
  const NeighbourhoodMapScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Neighbourhood map'),
      body: SizedBox.shrink(),
    );
  }
}
