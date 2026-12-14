import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';

/// Three questions about the experience you just did; +10 XP per correct
/// answer, up to 30 XP a day.
class TripTriviaScreen extends ConsumerWidget {
  const TripTriviaScreen({super.key, required this.code});

  final String code;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trivia = ref.watch(triviaProvider(code));
    return AppScaffold(
      topBar: TopBar(title: 'Trip trivia', subtitle: trivia.value?.experience.title, fallbackRoute: Routes.booking(code)),
      body: AsyncView<TriviaVm>(
        value: trivia,
        onRetry: () => ref.invalidate(triviaProvider(code)),
        skeleton: const SkeletonList(count: 4, withAvatar: false),
        builder: (context, v) => _Quiz(vm: v, code: code),
      ),
    );
  }
}

class _Quiz extends ConsumerStatefulWidget {
  const _Quiz({required this.vm, required this.code});

  final TriviaVm vm;
  final String code;

  @override
  ConsumerState<_Quiz> createState() => _QuizState();
}

class _QuizState extends ConsumerState<_Quiz> {
  late final Map<String, TriviaAnswer> _answers = <String, TriviaAnswer>{
    for (final e in widget.vm.attempts.entries)
      e.key: TriviaAnswer(
        correct: e.value.isCorrect,
        correctIndex: widget.vm.questions.firstWhere((q) => q.id == e.key).correctIndex,
        explanation: widget.vm.questions.firstWhere((q) => q.id == e.key).explanation,
        xp: 0,
      ),
  };
  late final Map<String, int> _chosen = <String, int>{for (final e in widget.vm.attempts.entries) e.key: e.value.chosenIndex};
  late int _index = _firstOpen();
  bool _busy = false;
  int _xpEarned = 0;

  int _firstOpen() {
    final i = widget.vm.questions.indexWhere((q) => !widget.vm.attempts.containsKey(q.id));
    return i < 0 ? widget.vm.questions.length : i;
  }

  Future<void> _answer(String qid, int choice) async {
    if (_answers.containsKey(qid) || _busy) return;
    setState(() {
      _busy = true;
      _chosen[qid] = choice;
    });
    final r = await ref.read(gamificationRepositoryProvider).answerTrivia(qid, choice);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (a) {
        setState(() {
          _answers[qid] = a;
          _xpEarned += a.xp;
        });
        unawaited(a.correct ? HapticFeedback.mediumImpact() : HapticFeedback.lightImpact());
      },
      (f) {
        setState(() => _chosen.remove(qid));
        Toast.show(context, f.message, kind: ToastKind.error);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final qs = widget.vm.questions;
    final done = _index >= qs.length;
    final correct = _answers.values.where((a) => a.correct).length;
    return ListView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
      children: <Widget>[
        ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  for (var i = 0; i < qs.length; i++)
                    Expanded(
                      child: Container(
                        height: 6,
                        margin: const EdgeInsets.symmetric(horizontal: 2),
                        decoration: BoxDecoration(
                          borderRadius: AppRadii.pillR,
                          color: switch (_answers[qs[i].id]?.correct) {
                            true => AppColors.success,
                            false => AppColors.danger,
                            null => i == _index ? AppColors.ink : AppColors.line,
                          },
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                widget.vm.xpLeftToday > 0 ? '+10 XP per correct answer · ${widget.vm.xpLeftToday} XP left today' : 'Daily trivia XP reached. Play for fun!',
                style: AppText.caption,
              ),
              const SizedBox(height: AppSpacing.lg),
              if (done) _summary(correct, qs.length) else _question(_index),
            ],
          ),
        ),
      ],
    );
  }

  Widget _question(int i) {
    final q = widget.vm.questions[i];
    final answer = _answers[q.id];
    final chosen = _chosen[q.id];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Text('Question ${i + 1} of ${widget.vm.questions.length}', style: AppText.overline),
        const SizedBox(height: AppSpacing.sm),
        Semantics(header: true, child: Text(q.question, style: AppText.h2)),
        const SizedBox(height: AppSpacing.lg),
        for (final (j, option) in q.options.indexed)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: _Option(
              label: option,
              state: answer == null
                  ? (chosen == j ? _OptionState.pending : _OptionState.idle)
                  : j == answer.correctIndex
                  ? _OptionState.correct
                  : (j == chosen ? _OptionState.wrong : _OptionState.idle),
              onTap: answer == null ? () => _answer(q.id, j) : null,
            ),
          ),
        if (answer != null) ...<Widget>[
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            color: answer.correct ? AppColors.successLight : AppColors.dangerLight,
            shadow: false,
            child: Semantics(
              liveRegion: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(answer.correct ? (answer.xp > 0 ? 'Correct! +${answer.xp} XP' : 'Correct!') : 'Not quite', style: AppText.title),
                  const SizedBox(height: AppSpacing.xs),
                  Text(answer.explanation, style: AppText.small),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
          AppButton(label: i + 1 < widget.vm.questions.length ? 'Next question' : 'See results', onPressed: () => setState(() => _index = i + 1)),
        ],
      ],
    );
  }

  Widget _summary(int correct, int total) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        const SizedBox(height: AppSpacing.lg),
        Icon(correct == total ? Icons.emoji_events_rounded : Icons.school_rounded, size: 64, color: correct == total ? AppColors.gold : AppColors.link),
        const SizedBox(height: AppSpacing.md),
        Text('$correct of $total correct', style: AppText.h1, textAlign: TextAlign.center),
        if (_xpEarned > 0)
          Text(
            '+$_xpEarned XP',
            style: AppText.h3.copyWith(color: AppColors.success),
            textAlign: TextAlign.center,
          ),
        const SizedBox(height: AppSpacing.md),
        const Text('Story cards from this trip are in your collection.', style: AppText.bodyMuted, textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.xl),
        AppButton(label: 'See story cards', onPressed: () => context.push(Routes.storyCards)),
        const SizedBox(height: AppSpacing.sm),
        AppButton.secondary(label: 'Back to trip', onPressed: () => context.canPop() ? context.pop() : context.go(Routes.booking(widget.code))),
      ],
    );
  }
}

enum _OptionState { idle, pending, correct, wrong }

class _Option extends StatelessWidget {
  const _Option({required this.label, required this.state, required this.onTap});

  final String label;
  final _OptionState state;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, border, icon) = switch (state) {
      _OptionState.idle => (AppColors.surface, AppColors.line, null),
      _OptionState.pending => (AppColors.skyLight, AppColors.link, null),
      _OptionState.correct => (AppColors.successLight, AppColors.success, Icons.check_circle_rounded),
      _OptionState.wrong => (AppColors.dangerLight, AppColors.danger, Icons.cancel_rounded),
    };
    return Semantics(
      button: onTap != null,
      label: '$label${state == _OptionState.correct ? ', correct answer' : (state == _OptionState.wrong ? ', your answer, wrong' : '')}',
      excludeSemantics: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.mdR,
          side: BorderSide(color: border, width: 1.5),
        ),
        child: InkWell(
          onTap: onTap,
          customBorder: const RoundedRectangleBorder(borderRadius: AppRadii.mdR),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
              child: Row(
                children: <Widget>[
                  Expanded(child: Text(label, style: AppText.bodyStrong)),
                  if (icon != null) Icon(icon, color: border),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
