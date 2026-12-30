import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/providers.dart';
import '../../domain/gamification/launch_games.dart';
import '../../widgets/widgets.dart';
import 'fetch.dart';

export '../../domain/gamification/launch_games.dart';

final passportProvider = StreamProvider.autoDispose<PassportVm?>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(gamificationRepositoryProvider).watchPassport();
});

final levelsProvider = StreamProvider.autoDispose<LevelsVm?>((ref) => ref.watch(gamificationRepositoryProvider).watchLevels());

final triviaProvider = FutureProvider.autoDispose.family<TriviaVm, String>(
  (ref, code) => fetchCached(ref, 'trivia:$code', () => ref.read(gamificationRepositoryProvider).trivia(code)),
);

/// Feature flags, by key.
final flagsProvider = StreamProvider<Map<String, bool>>((ref) => ref.watch(configRepositoryProvider).watchFlags());

/// Whether a game that waits for regular bookings is on. Off while loading.
bool gameOn(WidgetRef ref, LaterGame g) => LaterGame.on(ref.watch(flagsProvider).value ?? const <String, bool>{}, g);

/// " · +30 XP" while XP is on.
String xpNote(WidgetRef ref, int xp) => gameOn(ref, LaterGame.xpLevels) ? ' · +$xp XP' : '';

/// The page of a game that is off: says it's coming.
class GameGate extends ConsumerWidget {
  const GameGate({super.key, required this.game, this.or, required this.child});

  final LaterGame game;

  /// Another game that shares the page.
  final LaterGame? or;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final flags = ref.watch(flagsProvider);
    if (!flags.hasValue) return const AppScaffold(body: SkeletonList(count: 4));
    if (LaterGame.on(flags.value!, game) || (or != null && LaterGame.on(flags.value!, or!))) return child;
    return AppScaffold(
      topBar: TopBar(title: game.title, fallbackRoute: Routes.passport),
      body: EmptyState(
        icon: Icons.hourglass_empty_rounded,
        title: 'Coming later',
        message: 'For now there are area quests in your Sidequests.',
        actionLabel: 'Open Sidequests',
        onAction: () => context.go(Routes.passport),
      ),
    );
  }
}
