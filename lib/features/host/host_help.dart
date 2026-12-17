import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';

/// Opens a support chat about [topic].
Future<void> chatWithHostTeam(BuildContext context, WidgetRef ref, String topic) async {
  final r = await ref.read(supportRepositoryProvider).startChat(topic: topic);
  if (!context.mounted) return;
  r.fold((id) => context.push(Routes.supportChat(id)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
}

/// Opens the host guide, or the help page if it has been taken down.
Future<void> openHostGuide(BuildContext context, WidgetRef ref) async {
  final r = await ref.read(supportRepositoryProvider).searchFaqs('host guide');
  if (!context.mounted) return;
  final id = r.valueOrNull?.firstOrNull?.id;
  await context.push(id == null ? Routes.help : Routes.faqArticle(id));
}
