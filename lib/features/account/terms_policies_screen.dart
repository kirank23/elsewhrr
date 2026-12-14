import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class TermsPoliciesScreen extends ConsumerWidget {
  const TermsPoliciesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Terms and policies'),
      body: SizedBox.shrink(),
    );
  }
}
