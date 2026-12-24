import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/phone_hash.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import 'friend_qr.dart';
import 'person_tile.dart';

/// Search by username, match phone contacts (hashed on device) and people
/// you've been on trips with.
class AddFriendsScreen extends ConsumerStatefulWidget {
  const AddFriendsScreen({super.key});

  @override
  ConsumerState<AddFriendsScreen> createState() => _AddFriendsScreenState();
}

class _AddFriendsScreenState extends ConsumerState<AddFriendsScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<PersonVm>? _results;
  bool _searching = false;
  List<PersonVm>? _contacts;
  int _contactCount = 0;
  bool _matching = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    final q = v.trim().replaceFirst('@', '');
    if (q.length < 2) {
      setState(() {
        _results = null;
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    _debounce = Timer(const Duration(milliseconds: 350), () async {
      final r = await ref.read(socialRepositoryProvider).searchUsername(q);
      if (!mounted || _search.text.trim().replaceFirst('@', '') != q) return;
      setState(() {
        _searching = false;
        _results = r.valueOrNull ?? const <PersonVm>[];
      });
    });
  }

  Future<void> _myQr() async {
    final me = ref.read(meProvider).value?.profile;
    if (me == null) return;
    final scan = await BottomSheetX.show<bool>(context, overNav: true, builder: (_) => MyQrSheet(me: me));
    if ((scan ?? false) && mounted) await _scan();
  }

  Future<void> _scan() async {
    final r = await BottomSheetX.show<ScanResult>(context, overNav: true, builder: (_) => const FriendScannerSheet());
    if (r == null || !mounted) return;
    if (r.showMine) return _myQr();
    final username = FriendCode.username(r.code!);
    if (username == null) {
      Toast.show(context, 'That isn’t an Elsewhrr friend code.', kind: ToastKind.error);
      return;
    }
    await context.push(Routes.friend(username));
  }

  Future<void> _matchContacts() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Find friends from contacts?',
      message: 'We scramble (hash) each phone number on your phone and only send those codes. We never upload or store your address book.',
      confirmLabel: 'Allow',
    );
    if (!ok || !mounted) return;
    setState(() => _matching = true);
    final contacts = await ref.read(contactsRepositoryProvider).readContacts();
    final list = contacts.valueOrNull;
    if (list == null) {
      if (mounted) {
        setState(() => _matching = false);
        Toast.show(context, contacts.failureOrNull!.message, kind: ToastKind.error);
      }
      return;
    }
    final r = await ref.read(socialRepositoryProvider).matchContacts(<String>[for (final c in list) hashPhone(c.phoneE164)]);
    if (!mounted) return;
    setState(() {
      _matching = false;
      _contactCount = list.length;
      _contacts = r.valueOrNull;
    });
    final f = r.failureOrNull;
    if (f != null) Toast.show(context, f.message, kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    final wentWith = ref.watch(peopleYouWentWithProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Add friends', fallbackRoute: Routes.friendsPath),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                SearchField(controller: _search, hint: 'Search by @username', onChanged: _onSearch, autofocus: false),
                const SizedBox(height: AppSpacing.lg),
                if (_searching) const SkeletonList(count: 2),
                if (!_searching && _results != null) ...<Widget>[
                  if (_results!.isEmpty)
                    const Padding(
                      padding: EdgeInsets.only(bottom: AppSpacing.lg),
                      child: Text('Nobody with that username. Invite them instead?', style: AppText.bodyMuted, textAlign: TextAlign.center),
                    ),
                  for (final p in _results!) PersonTile(key: ValueKey<String>('s-${p.profile.id}'), person: p),
                  const SizedBox(height: AppSpacing.lg),
                ],
                ShortcutGrid(
                  items: <Shortcut>[
                    Shortcut(label: 'From contacts', icon: Icons.contacts_rounded, onTap: _matching ? null : _matchContacts, color: AppColors.sun),
                    Shortcut(label: 'Scan QR', icon: Icons.qr_code_scanner_rounded, onTap: _scan, color: AppColors.sky),
                    Shortcut(label: 'My QR', icon: Icons.qr_code_2_rounded, onTap: _myQr, color: AppColors.coral),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          MovingIcon(Icons.contacts_rounded, size: AppSizes.iconLg),
                          SizedBox(width: AppSpacing.md),
                          Expanded(child: Text('From your contacts', style: AppText.title)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      if (_contacts == null) ...<Widget>[
                        const Text('See which of your contacts are on Elsewhrr. Numbers are hashed on your phone first.', style: AppText.smallMuted),
                        const SizedBox(height: AppSpacing.md),
                        AppButton.secondary(
                          label: 'Find contacts',
                          icon: Icons.search_rounded,
                          loading: _matching,
                          onPressed: _matching ? null : _matchContacts,
                        ),
                      ] else ...<Widget>[
                        Text('Checked $_contactCount contacts · ${_contacts!.length} on Elsewhrr', style: AppText.smallMuted),
                        const SizedBox(height: AppSpacing.md),
                        for (final p in _contacts!) PersonTile(key: ValueKey<String>('c-${p.profile.id}'), person: p),
                        AppButton.ghost(label: 'Invite the rest', icon: Icons.card_giftcard_rounded, onPressed: () => context.push(Routes.invite)),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const SectionHeader(
                  title: 'People you went with',
                  padding: EdgeInsets.only(bottom: AppSpacing.sm),
                ),
                AsyncView<List<PersonVm>>(
                  value: wentWith,
                  onRetry: () => ref.invalidate(peopleYouWentWithProvider),
                  skeleton: const SkeletonList(count: 3),
                  isEmpty: (l) => l.isEmpty,
                  empty: const EmptyState(
                    compact: true,
                    icon: Icons.groups_outlined,
                    title: 'No one yet',
                    message: 'After a trip, people from your group show up here.',
                  ),
                  builder: (context, list) => Column(
                    children: <Widget>[for (final p in list) PersonTile(key: ValueKey<String>('w-${p.profile.id}'), person: p)],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
