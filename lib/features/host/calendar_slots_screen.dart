import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../widgets/widgets.dart';

class CalendarSlotsScreen extends ConsumerWidget {
  const CalendarSlotsScreen({super.key, required this.experienceId});

  final String experienceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const AppScaffold(
      topBar: TopBar(title: 'Calendar'),
      body: SizedBox.shrink(),
    );
  }
}
