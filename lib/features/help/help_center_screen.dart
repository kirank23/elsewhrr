import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

class HelpCenterScreen extends ConsumerStatefulWidget {
  const HelpCenterScreen({super.key});

  @override
  ConsumerState<HelpCenterScreen> createState() => _HelpCenterScreenState();
}

class _HelpCenterScreenState extends ConsumerState<HelpCenterScreen> {
  final _search = TextEditingController();
  Timer? _debounce;
  List<FaqArticle>? _results;
  bool _starting = false;

  @override
  void dispose() {
    _debounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _onSearch(String v) {
    _debounce?.cancel();
    if (v.trim().isEmpty) {
      setState(() => _results = null);
      return;
    }
    _debounce = Timer(const Duration(milliseconds: 300), () async {
      final r = await ref.read(supportRepositoryProvider).searchFaqs(v.trim());
      if (mounted) setState(() => _results = r.valueOrNull ?? const <FaqArticle>[]);
    });
  }

  Future<void> _chat({String? topic}) async {
    if (!await requireSignIn(context, ref, SignInReason.message) || !mounted) return;
    setState(() => _starting = true);
    final r = await ref.read(supportRepositoryProvider).startChat(topic: topic);
    if (!mounted) return;
    setState(() => _starting = false);
    r.fold((id) => context.push(Routes.supportChat(id)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  static IconData _topicIcon(String topic) => switch (topic) {
    'Booking' => Icons.confirmation_number_outlined,
    'Split pay' => Icons.groups_rounded,
    'Payments and refunds' => Icons.account_balance_wallet_outlined,
    'Credits and promos' => Icons.local_offer_outlined,
    'Safety' => Icons.health_and_safety_rounded,
    'Hosting' => Icons.storefront_outlined,
    _ => Icons.article_outlined,
  };

  @override
  Widget build(BuildContext context) {
    final help = ref.watch(helpCenterProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'How can we help?', highlight: 'help?', fallbackRoute: Routes.profile),
      bottomBar: AppButton(
        label: 'Chat with us',
        icon: Icons.chat_rounded,
        variant: AppButtonVariant.sun,
        tall: true,
        loading: _starting,
        onPressed: _starting ? null : () => _chat(),
      ),
      body: AsyncView<HelpCenterVm>(
        value: help,
        onRetry: () => ref.invalidate(helpCenterProvider),
        skeleton: const SkeletonList(count: 6, withAvatar: false),
        builder: (context, vm) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  SearchField(controller: _search, hint: 'Search help articles', onChanged: _onSearch),
                  const SizedBox(height: AppSpacing.lg),
                  if (_results != null) ...<Widget>[
                    if (_results!.isEmpty)
                      EmptyState(
                        compact: true,
                        icon: Icons.search_off_rounded,
                        title: 'No articles found',
                        message: 'Ask us in chat. We usually reply in minutes.',
                        actionLabel: 'Chat with us',
                        onAction: () => _chat(topic: _search.text.trim()),
                      )
                    else
                      SettingsGroup(
                        title: 'Results',
                        children: <Widget>[
                          for (final a in _results!)
                            SettingsRow(title: a.title, icon: Icons.article_outlined, onTap: () => context.push(Routes.faqArticle(a.id))),
                        ],
                      ),
                  ] else ...<Widget>[
                    if (vm.openTickets.isNotEmpty) ...<Widget>[
                      SettingsGroup(
                        title: 'Your conversations',
                        children: <Widget>[
                          for (final t in vm.openTickets)
                            SettingsRow(
                              title: t.topic,
                              subtitle: '${t.status == TicketStatus.waitingOnUser ? 'Waiting for you' : 'Open'} · ${t.createdAt.dayMonth}',
                              icon: t.priority == TicketPriority.safety ? Icons.health_and_safety_rounded : Icons.forum_outlined,
                              onTap: () => context.push(Routes.supportChat(t.id)),
                            ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.lg),
                    ],
                    AppCard(
                      color: AppColors.dangerLight,
                      shadow: false,
                      onTap: () => _chat(topic: 'Safety concern'),
                      child: const Row(
                        children: <Widget>[
                          AppIcon(Icons.health_and_safety_rounded, color: AppColors.danger),
                          SizedBox(width: AppSpacing.md),
                          Expanded(child: Text('Feeling unsafe on a trip? Report a safety issue. These go to the front of the queue.', style: AppText.small)),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (vm.popular.isNotEmpty)
                      SettingsGroup(
                        title: 'Popular',
                        children: <Widget>[
                          for (final a in vm.popular)
                            SettingsRow(title: a.title, icon: _topicIcon(a.topic), onTap: () => context.push(Routes.faqArticle(a.id))),
                        ],
                      ),
                    if (ref.watch(sessionProvider).value != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      SettingsGroup(
                        children: <Widget>[
                          SettingsRow(
                            title: 'Take the app tour',
                            icon: Icons.explore_rounded,
                            onTap: () async {
                              final router = GoRouter.of(context);
                              await ref.read(profileRepositoryProvider).setTourDue(true);
                              router.go(Routes.explore);
                            },
                          ),
                        ],
                      ),
                    ],
                    for (final e in vm.topics.entries) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      SettingsGroup(
                        title: e.key,
                        children: <Widget>[
                          for (final a in e.value)
                            SettingsRow(title: a.title, icon: Icons.article_outlined, onTap: () => context.push(Routes.faqArticle(a.id))),
                        ],
                      ),
                    ],
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
