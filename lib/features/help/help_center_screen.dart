import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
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
    setState(() => _starting = true);
    final r = await ref.read(supportRepositoryProvider).startChat(topic: topic);
    if (!mounted) return;
    setState(() => _starting = false);
    r.fold((id) => context.push(Routes.supportChat(id)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final help = ref.watch(helpCenterProvider);
    return AppScaffold(
      topBar: const TopBar(title: 'Help center', fallbackRoute: Routes.profile),
      bottomBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.md),
          child: ContentWidth(
            child: AppButton(label: 'Chat with us', icon: Icons.chat_rounded, loading: _starting, onPressed: _starting ? null : () => _chat()),
          ),
        ),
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
                  const Text('How can we help?', style: AppText.h1),
                  const SizedBox(height: AppSpacing.md),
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
                      RowGroup(
                        title: 'Results',
                        children: <Widget>[
                          for (final a in _results!)
                            SettingsRow(title: a.title, icon: Icons.article_outlined, onTap: () => context.push(Routes.faqArticle(a.id))),
                        ],
                      ),
                  ] else ...<Widget>[
                    if (vm.openTickets.isNotEmpty) ...<Widget>[
                      RowGroup(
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
                          Icon(Icons.health_and_safety_rounded, color: AppColors.danger),
                          SizedBox(width: AppSpacing.md),
                          Expanded(child: Text('Feeling unsafe on a trip? Report a safety issue. These go to the front of the queue.', style: AppText.small)),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    if (vm.popular.isNotEmpty)
                      RowGroup(
                        title: 'Popular',
                        children: <Widget>[
                          for (final a in vm.popular)
                            SettingsRow(title: a.title, icon: Icons.trending_up_rounded, onTap: () => context.push(Routes.faqArticle(a.id))),
                        ],
                      ),
                    for (final e in vm.topics.entries) ...<Widget>[
                      const SizedBox(height: AppSpacing.lg),
                      RowGroup(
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
