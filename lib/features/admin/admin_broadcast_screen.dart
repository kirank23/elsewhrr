import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class AdminBroadcastScreen extends ConsumerWidget {
  const AdminBroadcastScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Broadcast'),
      body: SizedBox.shrink(),
    );
  }
}
