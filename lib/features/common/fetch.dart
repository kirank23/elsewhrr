import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/result.dart';
import '../../data/providers.dart';

/// Last good value per user + key, so screens keep showing data offline.
final Map<String, Object?> _lastGood = <String, Object?>{};

/// Unwraps a repository result for a provider. On success the value is
/// remembered; when offline the remembered value is returned (and
/// `AsyncView` shows the offline banner). Other failures throw so
/// `AsyncView` renders its error state.
Future<T> fetchCached<T>(Ref ref, String key, Future<AppResult<T>> Function() call) async {
  final uid = ref.watch(sessionProvider.select((s) => s.value?.userId));
  final k = '$uid|$key';
  final result = await call();
  switch (result) {
    case Ok<T>(:final value):
      _lastGood[k] = value;
      return value;
    case Err<T>(:final failure):
      if (failure.isOffline && _lastGood.containsKey(k)) return _lastGood[k] as T;
      throw failure;
  }
}
