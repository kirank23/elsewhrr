import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class PaymentsInvoicesScreen extends ConsumerWidget {
  const PaymentsInvoicesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(topBar: TopBar(title: 'Payments and invoices'), body: SizedBox.shrink());
  }
}
