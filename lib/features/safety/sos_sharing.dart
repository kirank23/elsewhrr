import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/models.dart';
import '../../data/providers.dart';

/// My alert that is still sharing a location.
final openSosProvider = StreamProvider<SosAlert?>((ref) => ref.watch(safetyRepositoryProvider).watchOpenAlert());

/// Sends the phone's location while an alert is open. Watched by the app
/// itself, so sharing carries on after leaving the Emergency help screen.
final sosSharingProvider = Provider<void>((ref) {
  final id = ref.watch(openSosProvider.select((a) => a.value?.id));
  if (id == null) return;
  final timer = Timer.periodic(const Duration(seconds: 30), (_) async {
    final position = (await ref.read(locationRepositoryProvider).current()).valueOrNull;
    if (position == null || !ref.mounted) return;
    final r = await ref.read(safetyRepositoryProvider).updateSosLocation(id, position);
    // Past the two hours, or marked safe elsewhere.
    if (r.failureOrNull != null && ref.mounted) ref.invalidate(openSosProvider);
  });
  ref.onDispose(timer.cancel);
});
