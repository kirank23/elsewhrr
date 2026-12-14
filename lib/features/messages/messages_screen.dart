import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class MessagesScreen extends ConsumerWidget {
  const MessagesScreen({super.key, this.asHost = false});

  final bool asHost;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Messages'),
      body: SizedBox.shrink(),
    );
  }
}
