import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/result.dart';
import '../data/providers.dart';
import '../theme/theme.dart';
import 'skeleton.dart';
import 'state_views.dart';

/// Renders an [AsyncValue] the same way everywhere:
/// loading → skeleton (shown for at least 300 ms), data → 200 ms fade,
/// empty → [empty], error → [ErrorState] with Retry, offline → cached data
/// with [OfflineBanner] (or the offline error when nothing is cached).
class AsyncView<T> extends ConsumerStatefulWidget {
  const AsyncView({
    super.key,
    required this.value,
    required this.builder,
    this.skeleton,
    this.isEmpty,
    this.empty,
    this.onRetry,
    this.showOfflineBanner = true,
  });

  final AsyncValue<T> value;
  final Widget Function(BuildContext context, T data) builder;
  final Widget? skeleton;
  final bool Function(T data)? isEmpty;
  final Widget? empty;
  final VoidCallback? onRetry;
  final bool showOfflineBanner;

  @override
  ConsumerState<AsyncView<T>> createState() => _AsyncViewState<T>();
}

class _AsyncViewState<T> extends ConsumerState<AsyncView<T>> {
  DateTime? _loadingSince;
  Timer? _minTimer;
  bool _holdSkeleton = false;

  @override
  void initState() {
    super.initState();
    if (widget.value.isLoading && !widget.value.hasValue) _startLoading();
  }

  @override
  void didUpdateWidget(covariant AsyncView<T> old) {
    super.didUpdateWidget(old);
    final wasLoading = old.value.isLoading && !old.value.hasValue;
    final isLoading = widget.value.isLoading && !widget.value.hasValue;
    if (!wasLoading && isLoading) _startLoading();
    if (wasLoading && !isLoading) _finishLoading();
  }

  void _startLoading() {
    _loadingSince = DateTime.now();
    _holdSkeleton = false;
  }

  void _finishLoading() {
    final since = _loadingSince;
    if (since == null) return;
    final elapsed = DateTime.now().difference(since);
    if (elapsed < AppDurations.minSkeleton) {
      _holdSkeleton = true;
      _minTimer?.cancel();
      _minTimer = Timer(AppDurations.minSkeleton - elapsed, () {
        if (mounted) setState(() => _holdSkeleton = false);
      });
    }
    _loadingSince = null;
  }

  @override
  void dispose() {
    _minTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final offline = ref.watch(isOfflineProvider);
    final v = widget.value;
    final skeleton = widget.skeleton ?? const SkeletonPage();

    Widget child;
    String key;
    if ((v.isLoading && !v.hasValue) || _holdSkeleton) {
      child = skeleton;
      key = 'loading';
    } else if (v.hasValue) {
      final data = v.requireValue;
      final staleOffline = v.hasError && (v.error is AppFailure) && (v.error! as AppFailure).isOffline;
      if (widget.isEmpty != null && widget.isEmpty!(data) && widget.empty != null) {
        child = widget.empty!;
        key = 'empty';
      } else {
        child = widget.builder(context, data);
        key = 'data';
      }
      if ((offline || staleOffline) && widget.showOfflineBanner) {
        final content = child;
        child = LayoutBuilder(
          builder: (context, c) => c.hasBoundedHeight
              ? Column(
                  children: <Widget>[
                    const OfflineBanner(),
                    Expanded(child: content),
                  ],
                )
              : Column(mainAxisSize: MainAxisSize.min, children: <Widget>[const OfflineBanner(), content]),
        );
      }
    } else if (v.hasError) {
      child = ErrorState(error: v.error, onRetry: widget.onRetry);
      key = 'error';
    } else {
      child = skeleton;
      key = 'loading';
    }

    if (MediaQuery.disableAnimationsOf(context)) return child;
    return AnimatedSwitcher(
      duration: AppDurations.fade,
      switchInCurve: AppDurations.enter,
      switchOutCurve: AppDurations.exit,
      // Passes the page's width on, so left-aligned content stays left.
      layoutBuilder: (current, previous) => Stack(alignment: Alignment.topCenter, fit: StackFit.passthrough, children: <Widget>[...previous, ?current]),
      child: KeyedSubtree(key: ValueKey<String>(key), child: child),
    );
  }
}

/// [main], but still loading until each of [also] has its first value, so a
/// screen shows one placeholder and then everything at once. An error in
/// [also] doesn't hold the screen up: that part is just left out.
AsyncValue<T> together<T>(AsyncValue<T> main, List<AsyncValue<Object?>> also) {
  if (main.hasError || !main.hasValue) return main;
  for (final a in also) {
    if (!a.hasValue && !a.hasError) return AsyncLoading<T>();
  }
  return main;
}
