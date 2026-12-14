import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'fetch.dart';

final passportProvider = StreamProvider.autoDispose<PassportVm?>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(gamificationRepositoryProvider).watchPassport();
});

final levelsProvider = StreamProvider.autoDispose<LevelsVm?>((ref) => ref.watch(gamificationRepositoryProvider).watchLevels());

final questProvider = FutureProvider.autoDispose.family<QuestProgressVm, String>(
  (ref, id) => fetchCached(ref, 'quest:$id', () => ref.read(gamificationRepositoryProvider).quest(id)),
);

final neighbourhoodMapProvider = FutureProvider.autoDispose.family<NeighbourhoodMapVm, String>(
  (ref, cityId) => fetchCached(ref, 'map:$cityId', () => ref.read(gamificationRepositoryProvider).neighbourhoodMap(cityId)),
);

final triviaProvider = FutureProvider.autoDispose.family<TriviaVm, String>(
  (ref, code) => fetchCached(ref, 'trivia:$code', () => ref.read(gamificationRepositoryProvider).trivia(code)),
);

final guessProvider = FutureProvider.autoDispose<GuessVm>((ref) => fetchCached(ref, 'guess', () => ref.read(gamificationRepositoryProvider).guessGame()));

final storyCardsProvider = StreamProvider.autoDispose<List<StoryCardVm>>((ref) => ref.watch(gamificationRepositoryProvider).watchStoryCards());

/// Badges earned but not yet celebrated (shown once, full screen).
final pendingCelebrationsProvider = StreamProvider<List<CelebrationVm>>((ref) {
  ref.watch(sessionProvider.select((s) => s.value?.userId));
  return ref.watch(gamificationRepositoryProvider).watchPendingCelebrations();
});
