import 'dart:async';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

import '../../app/routes.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/gamification_providers.dart';

/// Full-screen badge celebration, shown once per badge.
class BadgeCelebrationScreen extends ConsumerStatefulWidget {
  const BadgeCelebrationScreen({super.key, required this.badgeId});

  final String badgeId;

  @override
  ConsumerState<BadgeCelebrationScreen> createState() => _BadgeCelebrationScreenState();
}

class _BadgeCelebrationScreenState extends ConsumerState<BadgeCelebrationScreen> {
  final GlobalKey _storyKey = GlobalKey();
  CelebrationVm? _vm;
  bool _marked = false;
  bool _sharing = false;

  CelebrationVm? _resolve() {
    final pending = ref.watch(pendingCelebrationsProvider).value;
    final hit = pending?.where((c) => c.badge.id == widget.badgeId).firstOrNull;
    if (hit != null) return hit;
    final passport = ref.watch(passportProvider).value;
    final b = passport?.badges.where((b) => b.badge.id == widget.badgeId && b.earned).firstOrNull;
    if (b == null) return null;
    return CelebrationVm(badge: b.badge, xpGained: 0, totalXp: passport!.profile.xp, cityName: b.cityName);
  }

  void _onFirstShow() {
    if (_marked) return;
    _marked = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(HapticFeedback.heavyImpact());
      unawaited(ref.read(gamificationRepositoryProvider).markCelebrated(widget.badgeId));
    });
  }

  void _done() => context.canPop() ? context.pop() : context.go(Routes.passport);

  Future<void> _share(CelebrationVm vm) async {
    setState(() => _sharing = true);
    try {
      final boundary = _storyKey.currentContext?.findRenderObject() as RenderRepaintBoundary?;
      final image = await boundary?.toImage(pixelRatio: 3);
      final bytes = await image?.toByteData(format: ui.ImageByteFormat.png);
      if (bytes == null) throw StateError('no image');
      await SharePlus.instance.share(
        ShareParams(
          files: <XFile>[XFile.fromData(bytes.buffer.asUint8List(), mimeType: 'image/png', name: 'wanderture-${vm.badge.slug}.png')],
          text: 'I just earned the ${vm.badge.name} badge on Wanderture!',
        ),
      );
    } on Object catch (e) {
      if (kDebugMode) debugPrint('share failed: $e');
      if (mounted) Toast.show(context, 'Couldn’t open sharing on this device.', kind: ToastKind.error);
    } finally {
      if (mounted) setState(() => _sharing = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    _vm ??= _resolve();
    final vm = _vm;
    if (vm == null) {
      final loading = ref.watch(passportProvider).isLoading;
      return AppScaffold(
        topBar: const TopBar(title: 'Badge', fallbackRoute: Routes.passport),
        body: loading
            ? const SkeletonList(count: 3)
            : EmptyState(
                icon: Icons.military_tech_outlined,
                title: 'Badge not found',
                message: 'Your badges live in your Passport.',
                actionLabel: 'Open Passport',
                onAction: () => context.go(Routes.passport),
              ),
      );
    }
    _onFirstShow();
    final b = vm.badge;
    final reduce = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: AppColors.ink,
      body: Stack(
        children: <Widget>[
          Positioned(
            left: -4000,
            top: 0,
            child: RepaintBoundary(
              key: _storyKey,
              child: _StoryArt(vm: vm),
            ),
          ),
          const Positioned.fill(child: AppLottie(AppLotties.confetti, decorative: true)),
          SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(AppSpacing.xxl),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Semantics(
                        liveRegion: true,
                        header: true,
                        child: Text('New badge!', style: AppText.overline.copyWith(color: AppColors.sun)),
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: reduce ? 1 : 0.3, end: 1),
                        duration: reduce ? Duration.zero : const Duration(milliseconds: 900),
                        curve: Curves.elasticOut,
                        builder: (context, s, child) => Transform.scale(scale: s, child: child),
                        child: BadgeMedal(category: b.category, tier: b.tier, label: b.name, city: vm.cityName, size: 180, shine: true),
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      Text(
                        b.name,
                        style: AppText.h1.copyWith(color: AppColors.onInk),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        vm.questName == null ? b.description : '${vm.questName} complete. ${b.description}',
                        style: AppText.body.copyWith(color: AppColors.mutedOnInk),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppSpacing.xl),
                      if (vm.xpGained > 0) ...<Widget>[
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Icon(Icons.bolt_rounded, color: AppColors.sun),
                            CountUp(
                              value: vm.xpGained,
                              style: AppText.stat.copyWith(color: AppColors.sun),
                              format: (v) => '+$v XP',
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xs),
                      ],
                      CountUp(
                        from: vm.totalXp - vm.xpGained,
                        value: vm.totalXp,
                        style: AppText.small.copyWith(color: AppColors.mutedOnInk),
                        format: (v) => '$v XP total',
                      ),
                      const SizedBox(height: AppSpacing.xxl),
                      _OnInkButton(
                        label: _sharing ? 'Preparing…' : 'Share to Instagram story',
                        icon: Icons.ios_share_rounded,
                        onPressed: _sharing ? null : () => _share(vm),
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppButton(label: 'Keep exploring', onPressed: _done),
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.sm),
                child: IconButton(
                  tooltip: 'Close',
                  onPressed: _done,
                  icon: const Icon(Icons.close_rounded, color: AppColors.onInk),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// White-outline button for the dark celebration background.
class _OnInkButton extends StatelessWidget {
  const _OnInkButton({required this.label, required this.icon, required this.onPressed});

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AppSizes.buttonHeight,
      child: OutlinedButton.icon(
        onPressed: onPressed,
        icon: Icon(icon, color: AppColors.onInk),
        label: Text(label, style: AppText.button.copyWith(color: AppColors.onInk)),
        style: OutlinedButton.styleFrom(
          side: const BorderSide(color: AppColors.mutedOnInk),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.buttonR),
          foregroundColor: AppColors.onInk,
        ),
      ),
    );
  }
}

/// 9:16 story image rendered off-screen for sharing.
class _StoryArt extends StatelessWidget {
  const _StoryArt({required this.vm});

  final CelebrationVm vm;

  @override
  Widget build(BuildContext context) {
    final b = vm.badge;
    final tier = switch (b.tier) {
      BadgeTier.bronze => 'Bronze',
      BadgeTier.silver => 'Silver',
      BadgeTier.gold => 'Gold',
    };
    return MediaQuery(
      data: const MediaQueryData(size: Size(360, 640), textScaler: TextScaler.noScaling),
      child: Container(
        width: 360,
        height: 640,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: <Color>[AppColors.headerTop, AppColors.headerBottom, AppColors.sunLight],
          ),
        ),
        padding: const EdgeInsets.all(AppSpacing.xxxl),
        child: Column(
          children: <Widget>[
            Text('WANDERTURE', style: AppText.overline.copyWith(letterSpacing: 3)),
            const Spacer(),
            BadgeMedal(category: b.category, tier: b.tier, label: b.name, city: vm.cityName, size: 200, shine: true),
            const SizedBox(height: AppSpacing.xxl),
            const Text('I earned', style: AppText.bodyMuted),
            Text(b.name, style: AppText.h1, textAlign: TextAlign.center),
            const SizedBox(height: AppSpacing.xs),
            Text('$tier badge${vm.cityName == null ? '' : ' · ${vm.cityName}'}', style: AppText.body),
            const Spacer(),
            const Text('Offbeat local experiences across India', style: AppText.caption),
          ],
        ),
      ),
    );
  }
}
