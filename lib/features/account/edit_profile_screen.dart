import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/phone_input_formatter.dart';
import '../../core/validators.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/pick_avatar.dart';

class EditProfileScreen extends ConsumerWidget {
  const EditProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final me = ref.watch(meProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Edit profile', fallbackRoute: Routes.profile),
      body: AsyncView<MeVm?>(
        value: me,
        onRetry: () => ref.invalidate(meProvider),
        isEmpty: (m) => m == null,
        empty: const EmptyState(icon: Icons.person_off_rounded, title: 'Not signed in', message: 'Log in to edit your profile.'),
        builder: (context, m) => _Form(profile: m!.profile),
      ),
    );
  }
}

class _Form extends ConsumerStatefulWidget {
  const _Form({required this.profile});

  final Profile profile;

  @override
  ConsumerState<_Form> createState() => _FormState();
}

class _FormState extends ConsumerState<_Form> {
  final _form = GlobalKey<FormState>();
  late final _name = TextEditingController(text: widget.profile.fullName);
  late final _username = TextEditingController(text: widget.profile.username);
  late final _about = TextEditingController(text: widget.profile.about ?? '');
  late final _email = TextEditingController(text: widget.profile.email ?? '');
  late final Set<String> _interests = <String>{...widget.profile.interests};
  late String? _avatar = widget.profile.avatarUrl;
  Timer? _debounce;
  bool? _usernameFree;
  bool _checking = false;
  bool _saving = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _name.dispose();
    _username.dispose();
    _about.dispose();
    _email.dispose();
    super.dispose();
  }

  void _onUsername(String v) {
    _debounce?.cancel();
    final u = v.trim().toLowerCase();
    if (u == widget.profile.username || Validators.username(u) != null) {
      setState(() {
        _usernameFree = null;
        _checking = false;
      });
      return;
    }
    setState(() => _checking = true);
    _debounce = Timer(const Duration(milliseconds: 400), () async {
      final r = await ref.read(profileRepositoryProvider).isUsernameAvailable(u);
      if (!mounted || _username.text.trim().toLowerCase() != u) return;
      setState(() {
        _checking = false;
        _usernameFree = r.valueOrNull;
      });
    });
  }

  Future<void> _pickPhoto() async {
    final url = await pickAvatar(context);
    if (url != null && mounted) setState(() => _avatar = url);
  }

  Future<void> _addPhone() async {
    final done = await BottomSheetX.show<bool>(context, title: 'Add phone number', builder: (_) => const _PhoneAdd());
    if (done == true && mounted) Toast.show(context, 'Phone number added', kind: ToastKind.success);
  }

  Future<void> _save() async {
    if (!(_form.currentState?.validate() ?? false)) return;
    if (_usernameFree == false) {
      Toast.show(context, 'That username is taken', kind: ToastKind.error);
      return;
    }
    setState(() => _saving = true);
    final container = ProviderScope.containerOf(context, listen: false);
    final r = await ref
        .read(profileRepositoryProvider)
        .update(
          fullName: _name.text.trim(),
          username: _username.text.trim().toLowerCase(),
          about: _about.text.trim(),
          email: _email.text.trim(),
          avatarUrl: _avatar,
          interests: _interests.toList(),
        );
    // "For you" on Explore follows the interests.
    if (r.isOk) container.invalidate(homeFeedProvider);
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold((_) {
      Toast.show(context, 'Profile saved', kind: ToastKind.success);
      context.canPop() ? context.pop() : context.go(Routes.profile);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final p = widget.profile;
    Widget? usernameSuffix;
    if (_checking) {
      usernameSuffix = const AppIcon(Icons.hourglass_top_rounded, color: AppColors.muted, semanticLabel: 'Checking');
    } else if (_usernameFree == true) {
      usernameSuffix = const AppIcon(Icons.check_circle_rounded, color: AppColors.green, semanticLabel: 'Available');
    } else if (_usernameFree == false) {
      usernameSuffix = const AppIcon(Icons.error_rounded, color: AppColors.danger, semanticLabel: 'Taken');
    }
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Center(
                  child: Stack(
                    children: <Widget>[
                      Avatar(name: _name.text, url: _avatar, size: AppSizes.avatarXl),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: AppIconButton(icon: Icons.photo_camera_rounded, label: 'Change photo', filled: true, onPressed: _pickPhoto),
                      ),
                    ],
                  ),
                ),
                if (_avatar != null)
                  Center(
                    child: AppButton.ghost(label: 'Remove photo', onPressed: () => setState(() => _avatar = null)),
                  ),
                const SizedBox(height: AppSpacing.xl),
                AppTextField(
                  label: 'Name',
                  controller: _name,
                  validator: Validators.name,
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Username',
                  controller: _username,
                  prefixText: '@',
                  validator: Validators.username,
                  onChanged: _onUsername,
                  suffix: usernameSuffix,
                  errorText: _usernameFree == false ? 'Taken. Try adding a number.' : null,
                  helper: _usernameFree == true ? 'Available' : 'Friends find you with this. Lowercase letters, numbers, dots, underscores.',
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9_.]')), LengthLimitingTextInputFormatter(20)],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(label: 'About you', controller: _about, hint: 'Weekend trekker, chai enthusiast…', maxLines: 3, minLines: 2, maxLength: 160),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Email (for invoices)',
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  autofillHints: const <String>[AutofillHints.email],
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Phone', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.xs),
                AppCard(
                  shadow: false,
                  border: Border.all(color: AppColors.line, width: AppSizes.outline),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: AppSpacing.xs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            Text(p.phoneE164 ?? 'No phone number', style: AppText.body),
                            if (p.phoneE164 != null) const Sticker('Verified', color: AppColors.greenLight),
                          ],
                        ),
                      ),
                      if (p.phoneE164 == null) AppButton.ghost(label: 'Add', onPressed: _addPhone),
                    ],
                  ),
                ),
                if (p.phoneE164 != null) ...<Widget>[
                  const SizedBox(height: AppSpacing.xs),
                  const Text('You log in with this number, so it can’t be changed.', style: AppText.caption),
                ],
                const SizedBox(height: AppSpacing.lg),
                Text('Interests', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: AppSpacing.sm),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final c in categories)
                      AppChip(
                        label: c.name,
                        icon: AppIcons.of(c.icon),
                        selected: _interests.contains(c.id),
                        onTap: () => setState(() => _interests.contains(c.id) ? _interests.remove(c.id) : _interests.add(c.id)),
                      ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                AppButton(label: 'Save', loading: _saving, onPressed: _saving ? null : _save),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PhoneAdd extends ConsumerStatefulWidget {
  const _PhoneAdd();

  @override
  ConsumerState<_PhoneAdd> createState() => _PhoneAddState();
}

class _PhoneAddState extends ConsumerState<_PhoneAdd> {
  final _form = GlobalKey<FormState>();
  final _phone = TextEditingController();
  bool _codeSent = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    super.dispose();
  }

  Future<void> _verify(String code) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    final r = await ref.read(profileRepositoryProvider).addPhone(phone: _phone.text, otp: code);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) => Navigator.of(context).pop(true), (f) => setState(() => _error = f.message));
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.md, AppSpacing.xxl, AppSpacing.xl),
        child: Form(
          key: _form,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (!_codeSent) ...<Widget>[
                AppTextField(
                  label: 'Mobile number',
                  controller: _phone,
                  prefixText: '+91  ',
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  inputFormatters: const <TextInputFormatter>[PhoneInputFormatter()],
                  validator: Validators.phone,
                  autofocus: true,
                ),
                const SizedBox(height: AppSpacing.xl),
                AppButton(
                  label: 'Send code',
                  onPressed: () {
                    if (_form.currentState?.validate() ?? false) setState(() => _codeSent = true);
                  },
                ),
              ] else ...<Widget>[
                Text('Enter the code we sent to +91 ${_phone.text}. (Demo: 123456)', style: AppText.bodyMuted),
                const SizedBox(height: AppSpacing.lg),
                OtpField(onCompleted: _verify, hasError: _error != null, enabled: !_busy),
                if (_error != null) ...<Widget>[const SizedBox(height: AppSpacing.sm), Text(_error!, style: AppText.small.copyWith(color: AppColors.danger))],
                const SizedBox(height: AppSpacing.lg),
                AppButton.ghost(label: 'Use a different number', expand: true, onPressed: () => setState(() => _codeSent = false)),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
