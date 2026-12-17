import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/extensions/datetime_x.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';

class FaqArticleScreen extends ConsumerStatefulWidget {
  const FaqArticleScreen({super.key, required this.articleId});

  final String articleId;

  @override
  ConsumerState<FaqArticleScreen> createState() => _FaqArticleScreenState();
}

class _FaqArticleScreenState extends ConsumerState<FaqArticleScreen> {
  bool? _voted;

  Future<void> _vote(bool helpful) async {
    if (!await requireSignIn(context, ref, SignInReason.account) || !mounted) return;
    setState(() => _voted = helpful);
    final r = await ref.read(supportRepositoryProvider).vote(widget.articleId, helpful);
    if (!mounted) return;
    final f = r.failureOrNull;
    if (f != null) {
      setState(() => _voted = null);
      Toast.show(context, f.message, kind: ToastKind.error);
    }
  }

  Future<void> _chat(String topic) async {
    if (!await requireSignIn(context, ref, SignInReason.message)) return;
    final r = await ref.read(supportRepositoryProvider).startChat(topic: topic);
    if (!mounted) return;
    r.fold((id) => context.push(Routes.supportChat(id)), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final article = ref.watch(faqArticleProvider(widget.articleId));
    return AppScaffold(
      topBar: TopBar(title: article.value?.article.title ?? 'Help', kicker: article.value?.article.topic, fallbackRoute: Routes.help),
      body: AsyncView<FaqArticleVm>(
        value: article,
        onRetry: () => ref.invalidate(faqArticleProvider(widget.articleId)),
        skeleton: const Padding(padding: EdgeInsets.all(AppSpacing.page), child: SkeletonText(lines: 10)),
        builder: (context, vm) {
          final a = vm.article;
          final voted = _voted ?? vm.myVote;
          return ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
            children: <Widget>[
              ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    Text('Updated ${a.updatedAt.longDate}', style: AppText.caption),
                    const SizedBox(height: AppSpacing.lg),
                    MarkdownText(a.bodyMd),
                    if (a.actionLabel != null && a.actionDeepLink != null) ...<Widget>[
                      const SizedBox(height: AppSpacing.md),
                      AppButton(label: a.actionLabel!, onPressed: () => context.push(Routes.fromDeepLink(a.actionDeepLink!))),
                    ],
                    const SizedBox(height: AppSpacing.xl),
                    AppCard(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(voted == null ? 'Was this helpful?' : 'Thanks for telling us!', style: AppText.title, textAlign: TextAlign.center),
                          const SizedBox(height: AppSpacing.md),
                          Row(
                            children: <Widget>[
                              Expanded(
                                child: AppButton.secondary(
                                  label: 'Yes',
                                  icon: voted == true ? Icons.thumb_up_rounded : Icons.thumb_up_outlined,
                                  onPressed: voted == null ? () => _vote(true) : null,
                                ),
                              ),
                              const SizedBox(width: AppSpacing.md),
                              Expanded(
                                child: AppButton.secondary(
                                  label: 'No',
                                  icon: voted == false ? Icons.thumb_down_rounded : Icons.thumb_down_outlined,
                                  onPressed: voted == null ? () => _vote(false) : null,
                                ),
                              ),
                            ],
                          ),
                          if (voted == false) ...<Widget>[
                            const SizedBox(height: AppSpacing.md),
                            AppButton(label: 'Chat with us', icon: Icons.chat_rounded, onPressed: () => _chat(a.title)),
                          ],
                        ],
                      ),
                    ),
                    if (vm.related.isNotEmpty) ...<Widget>[
                      const SizedBox(height: AppSpacing.xl),
                      SettingsGroup(
                        title: 'Related',
                        children: <Widget>[
                          for (final r in vm.related)
                            SettingsRow(title: r.title, icon: Icons.article_outlined, onTap: () => context.push(Routes.faqArticle(r.id))),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
