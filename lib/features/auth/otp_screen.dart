import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class OtpScreen extends ConsumerWidget {
  const OtpScreen({super.key, this.phone});

  final String? phone;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(topBar: TopBar(title: 'Verify'), body: SizedBox.shrink());
  }
}
