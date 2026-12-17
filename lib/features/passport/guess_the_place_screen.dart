import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/shells.dart';
import '../../core/money.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';

/// Weekly photo puzzle: each clue sharpens the photo and lowers the XP.
class GuessThePlaceScreen extends ConsumerWidget {
  const GuessThePlaceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(guessProvider);
    return AppScaffold(
      nav: const CustomerNav(CustomerTab.explore),
      topBar: const TopBar(title: 'Guess the place', fallbackRoute: Routes.passport),
      body: AsyncView<GuessVm>(
        value: game,
        onRetry: () => ref.invalidate(guessProvider),
        skeleton: const Padding(padding: EdgeInsets.all(AppSpacing.page), child: SkeletonBox(height: 300)),
        builder: (context, v) => _Game(key: ValueKey<String>(v.game.id), vm: v),
      ),
    );
  }
}

class _Game extends ConsumerStatefulWidget {
  const _Game({super.key, required this.vm});

  final GuessVm vm;

  @override
  ConsumerState<_Game> createState() => _GameState();
}

class _GameState extends ConsumerState<_Game> {
  final _guess = TextEditingController();
  late int _clues = widget.vm.cluesRevealed;
  late final List<String> _wrong = <String>[for (final a in widget.vm.attempts.where((a) => !a.isCorrect)) a.guess];
  GuessResult? _result;
  bool _busy = false;

  static const List<double> _blur = <double>[18, 12, 7, 3];
  static int xpFor(int clues) => switch (clues) {
    1 => 50,
    2 => 40,
    3 => 30,
    _ => 20,
  };

  @override
  void dispose() {
    _guess.dispose();
    super.dispose();
  }

  bool get _solved => widget.vm.solved || (_result?.correct ?? false);

  Future<void> _submit() async {
    final g = _guess.text.trim();
    if (g.isEmpty) return;
    setState(() => _busy = true);
    final r = await ref.read(gamificationRepositoryProvider).submitGuess(widget.vm.game.id, g, _clues);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((res) {
      setState(() {
        _result = res;
        if (!res.correct) _wrong.add(g);
      });
      if (res.correct) {
        unawaited(HapticFeedback.mediumImpact());
        _guess.clear();
      } else {
        unawaited(HapticFeedback.lightImpact());
      }
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.vm.game;
    final maxClues = g.clues.length;
    final sigma = _solved ? 0.0 : _blur[(_clues - 1).clamp(0, _blur.length - 1)];
    final answer = _result?.answer ?? (widget.vm.solved ? g.answer : null);
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.navClearance),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text('THIS WEEK IN ${widget.vm.cityName.toUpperCase()}', style: AppText.overline),
              const SizedBox(height: AppSpacing.sm),
              ClipRRect(
                borderRadius: AppRadii.cardR,
                child: AspectRatio(
                  aspectRatio: 4 / 3,
                  child: TweenAnimationBuilder<double>(
                    tween: Tween<double>(end: sigma),
                    duration: AppDurations.page,
                    builder: (context, s, child) => ImageFiltered(
                      imageFilter: ui.ImageFilter.blur(sigmaX: s, sigmaY: s),
                      child: child,
                    ),
                    child: ExperienceImage(
                      url: g.imageUrl,
                      categoryId: '',
                      alt: _solved ? 'Photo of ${g.answer}' : 'A blurred photo of a mystery place',
                      cacheWidth: 900,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_solved) ...<Widget>[
                AppCard(
                  color: AppColors.greenLight,
                  shadow: false,
                  child: Column(
                    children: <Widget>[
                      const Icon(Icons.celebration_rounded, size: 40, color: AppColors.green),
                      const SizedBox(height: AppSpacing.sm),
                      Semantics(
                        liveRegion: true,
                        child: Text('It’s $answer!', style: AppText.h2, textAlign: TextAlign.center),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      if (_result != null && _result!.correct)
                        Text(
                          <String>['+${_result!.xp} XP', if (_result!.creditPaise > 0) '${Money.format(_result!.creditPaise)} credit'].join(' · '),
                          style: AppText.bodyStrong,
                        )
                      else
                        const Text('You solved this week’s puzzle. A new one drops on Monday.', style: AppText.body, textAlign: TextAlign.center),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppButton.secondary(label: 'Find experiences nearby', onPressed: () => context.push(Routes.search(answer ?? ''))),
              ] else ...<Widget>[
                Row(
                  children: <Widget>[
                    const Expanded(child: Text('Clues', style: AppText.title)),
                    Sticker('Worth ${xpFor(_clues)} XP', icon: Icons.bolt_rounded),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                for (var i = 0; i < _clues && i < maxClues; i++)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: AppCard(
                      shadow: false,
                      border: Border.all(color: AppColors.line),
                      padding: const EdgeInsets.all(AppSpacing.md),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text('${i + 1}', style: AppText.bodyStrong),
                          const SizedBox(width: AppSpacing.md),
                          Expanded(child: Text(g.clues[i], style: AppText.body)),
                        ],
                      ),
                    ),
                  ),
                if (_clues < maxClues)
                  AppButton.ghost(label: 'Reveal another clue (−10 XP)', icon: Icons.lightbulb_outline_rounded, onPressed: () => setState(() => _clues++)),
                const SizedBox(height: AppSpacing.md),
                AppTextField(
                  label: 'Your guess',
                  controller: _guess,
                  hint: 'Name the place',
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  errorText: _result != null && !_result!.correct ? 'Not quite. Try again or take another clue.' : null,
                ),
                const SizedBox(height: AppSpacing.md),
                AppButton(label: 'Guess', variant: AppButtonVariant.sun, loading: _busy, onPressed: _busy ? null : _submit),
                if (_wrong.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[for (final w in _wrong) StatusPill(label: w, icon: Icons.close_rounded, color: AppColors.dangerLight)],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                const Text(
                  'Close spellings count. Correct answers earn XP and sometimes a little credit.',
                  style: AppText.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
