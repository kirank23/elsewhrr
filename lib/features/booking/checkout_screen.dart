import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class CheckoutScreen extends ConsumerWidget {
  const CheckoutScreen({super.key, required this.slotId});

  final String slotId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(topBar: TopBar(title: 'Checkout'), body: SizedBox.shrink());
  }
}
