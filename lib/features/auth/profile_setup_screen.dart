import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/money.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/pick_avatar.dart';

/// One page: optional photo, first name, city, interests, then the
/// the notification choice.
class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key, this.from, this.booking = false});

  /// The page to open afterwards; null returns to the screen below, or Home.
  final String? from;

  /// On the way to checkout: interests and notifications can wait.
  final bool booking;

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  late final _friendCode = TextEditingController(text: Routes.inviteCodeIn(widget.from));
  String? _codeError;

  /// Added already, so trying again after another problem doesn't resend it.
  FriendCodeVm? _joined;
  final _scroll = ScrollController();
  String? _avatar;
  String? _cityId;
  final Set<String> _interests = <String>{};

  /// Marketing is opt-in: off until the user says yes.
  bool _dealAlerts = false;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _friendCode.dispose();
    _scroll.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final url = await pickAvatar(context);
    if (url != null && mounted) setState(() => _avatar = url);
  }

  Future<void> _finish() async {
    if (!(_form.currentState?.validate() ?? false)) {
      // The name field may be scrolled out of sight.
      _scroll.jumpTo(0);
      return;
    }
    if (_cityId == null) return Toast.show(context, 'Pick the city you’ll explore first', kind: ToastKind.error);
    if (!widget.booking && _interests.isEmpty) return Toast.show(context, 'Pick at least one thing you enjoy', kind: ToastKind.error);
    setState(() => _saving = true);
    // Before the profile is saved: that can close this screen, and a wrong code
    // needs fixing here.
    if (_joined == null && _friendCode.text.trim().isNotEmpty) {
      final r = await ref.read(socialRepositoryProvider).redeemFriendCode(_friendCode.text);
      if (!mounted) return;
      if (r.failureOrNull case final f?) {
        setState(() {
          _saving = false;
          _codeError = f.message;
        });
        return;
      }
      _joined = r.valueOrNull;
    }
    final repo = ref.read(profileRepositoryProvider);
    final container = ProviderScope.containerOf(context, listen: false);
    // The photo goes first: finishing setup can close this screen.
    var failure = _avatar == null ? null : (await repo.update(avatarUrl: _avatar)).failureOrNull;
    failure ??= (await repo.completeSetup(
      fullName: _name.text.trim(),
      cityId: _cityId!,
      interests: _interests.toList(),
      dealAlerts: _dealAlerts,
    )).failureOrNull;
    // "For you" on Explore follows the interests, even if this screen has closed.
    if (failure == null) container.invalidate(homeFeedProvider);
    if (!mounted) return;
    setState(() => _saving = false);
    if (failure != null) return Toast.show(context, failure.message, kind: ToastKind.error);
    final first = _name.text.trim().split(' ').first;
    Toast.show(
      context,
      _joined == null ? 'Welcome to Elsewhrr, $first!' : 'Welcome, $first! ${Money.format(_joined!.rewardPaise)} is in your credits.',
      kind: ToastKind.success,
    );
    finishSignIn(context, from: widget.from);
  }

  @override
  Widget build(BuildContext context) {
    final cities = ref.watch(citiesProvider);
    final categories = ref.watch(categoriesProvider);
    // With a single city open there's nothing to choose.
    final live = (cities.value ?? const <City>[]).where((c) => c.isLive).toList();
    if (live.length == 1) _cityId ??= live.first.id;
    final label = AppText.small.copyWith(fontWeight: FontWeight.w700);
    return AppScaffold(
      gradientHeight: 260,
      topBar: TopBar(
        showBack: context.canPop(),
        actions: const <Widget>[
          Sticker('Step 2 of 2', color: AppColors.ink, angle: AppTilt.stickerAlt),
          SizedBox(width: AppSpacing.sm),
        ],
      ),
      bottomBar: ContentWidth(
        maxWidth: 480,
        child: AppButton(
          label: widget.booking ? 'Continue to payment' : 'Start exploring',
          variant: AppButtonVariant.sun,
          tall: true,
          loading: _saving,
          onPressed: _saving ? null : _finish,
        ),
      ),
      body: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
        child: ContentWidth(
          maxWidth: 480,
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const StepBar(done: 2, total: 2),
                const SizedBox(height: AppSpacing.lg),
                Row(
                  children: <Widget>[
                    _PhotoButton(name: _name.text, url: _avatar, onTap: _pickPhoto),
                    const SizedBox(width: AppSpacing.lg),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          const HighlightText('Almost done'),
                          const SizedBox(height: AppSpacing.xs),
                          Text('Add a photo so your group knows who you are (optional)', style: AppText.small.copyWith(color: AppColors.inkSoft)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppTextField(
                  label: 'Your first name',
                  controller: _name,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const <String>[AutofillHints.givenName],
                  textInputAction: TextInputAction.done,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Your city', style: label),
                const SizedBox(height: AppSpacing.sm),
                AsyncView<List<City>>(
                  value: cities,
                  onRetry: () => ref.invalidate(citiesProvider),
                  skeleton: const SkeletonText(lines: 2),
                  builder: (context, list) => Align(
                    alignment: Alignment.centerLeft,
                    child: Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final c in list.where((c) => c.isLive))
                          AppChip(label: c.name, selected: _cityId == c.id, onTap: () => setState(() => _cityId = c.id)),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                if (!widget.booking) ...<Widget>[
                  Text('What do you enjoy? Pick a few', style: label),
                  const SizedBox(height: AppSpacing.sm),
                  AsyncView<List<ExperienceCategory>>(
                    value: categories,
                    onRetry: () => ref.invalidate(categoriesProvider),
                    skeleton: const SkeletonText(lines: 3),
                    builder: (context, list) => Wrap(
                      spacing: AppSpacing.sm,
                      runSpacing: AppSpacing.sm,
                      children: <Widget>[
                        for (final c in list)
                          AppChip(
                            label: c.name,
                            selected: _interests.contains(c.id),
                            onTap: () => setState(() => _interests.contains(c.id) ? _interests.remove(c.id) : _interests.add(c.id)),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                AppTextField(
                  label: 'Friend’s code (optional)',
                  controller: _friendCode,
                  enabled: _joined == null,
                  hint: 'Enter code',
                  helper: 'Get credits for your first booking.',
                  errorText: _codeError,
                  textCapitalization: TextCapitalization.characters,
                  textInputAction: TextInputAction.done,
                  onChanged: (_) => _codeError == null ? null : setState(() => _codeError = null),
                ),
                if (widget.booking) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const Text('You can add your interests later, in your profile.', style: AppText.smallMuted),
                ] else ...<Widget>[
                  const SizedBox(height: AppSpacing.md),
                  _SwitchRow(
                    title: 'Notifications',
                    body: 'Trip reminders and deals. Updates about trips you’ve booked always come through.',
                    value: _dealAlerts,
                    onChanged: (v) => setState(() => _dealAlerts = v),
                  ),
                  const Divider(height: 1, color: AppColors.divider),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Dashed circle with a plus; shows the photo once one is picked.
class _PhotoButton extends StatelessWidget {
  const _PhotoButton({required this.name, required this.url, required this.onTap});

  final String name;
  final String? url;
  final VoidCallback onTap;

  static const double _size = 78;

  @override
  Widget build(BuildContext context) {
    if (url == null) {
      return DashedBox(
        radius: _size / 2,
        color: AppColors.surface,
        padding: EdgeInsets.zero,
        onTap: onTap,
        semanticLabel: 'Add a photo',
        child: const SizedBox.square(
          dimension: _size,
          child: AppIcon(Icons.add_rounded, size: AppSizes.iconXl),
        ),
      );
    }
    return Semantics(
      button: true,
      label: 'Change photo',
      excludeSemantics: true,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Avatar(name: name, url: url, size: _size),
      ),
    );
  }
}

class _SwitchRow extends StatelessWidget {
  const _SwitchRow({required this.title, required this.body, required this.value, required this.onChanged});

  final String title;
  final String body;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(title, style: AppText.title),
                const SizedBox(height: AppSpacing.xxs),
                Text(body, style: AppText.caption),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          AppSwitch(value: value, onChanged: onChanged, semanticLabel: title),
        ],
      ),
    );
  }
}
