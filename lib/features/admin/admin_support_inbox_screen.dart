import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class AdminSupportInboxScreen extends ConsumerWidget {
  const AdminSupportInboxScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Support inbox'),
      body: SizedBox.shrink(),
    );
  }
}
