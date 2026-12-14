import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class AdminHostApplicationsScreen extends ConsumerWidget {
  const AdminHostApplicationsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Host applications'),
      body: SizedBox.shrink(),
    );
  }
}
