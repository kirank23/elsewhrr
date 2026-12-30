import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../data/enums/enums.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/fetch.dart';

final reportSubjectProvider = FutureProvider.autoDispose.family<ReportSubject, (ReportTarget, String)>(
  (ref, a) => fetchCached(ref, 'report:${a.$1.name}:${a.$2}', () => ref.read(socialRepositoryProvider).reportSubject(a.$1, a.$2)),
);

/// Reports a review, a message or a person, and can block them too. Pops with
/// true when the person was blocked.
class ReportScreen extends ConsumerStatefulWidget {
  const ReportScreen({super.key, required this.type, required this.id});

  final ReportTarget type;
  final String id;

  @override
  ConsumerState<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends ConsumerState<ReportScreen> {
  final _details = TextEditingController();
  String? _reason;
  bool _block = false;
  bool _busy = false;

  late final String _what = switch (widget.type) {
    ReportTarget.review => 'review',
    ReportTarget.message => 'message',
    _ => 'profile',
  };

  late final List<String> _reasons = <String>[
    'Spam, ads or a fake $_what',
    'Asks to pay or chat outside Elsewhrr',
    'Hateful, harassing or threatening',
    'Shares someone’s personal details',
    'Something else',
  ];

  @override
  void dispose() {
    _details.dispose();
    super.dispose();
  }

  void _leave([bool blocked = false]) => context.canPop() ? context.pop(blocked) : context.go(Routes.explore);

  Future<void> _send(ReportSubject s) async {
    setState(() => _busy = true);
    final text = _details.text.trim();
    final r = await ref.read(socialRepositoryProvider).report(s.type, s.id, _reason!, details: text.isEmpty ? null : text, block: _block);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) {
      if (_block) {
        ref
          ..invalidate(experienceReviewsProvider)
          ..invalidate(friendProfileProvider)
          ..invalidate(squadProvider);
      }
      Toast.show(context, _block ? 'Report sent, and ${s.name} is blocked.' : 'Report sent. We’ll look at it within 24 hours.', kind: ToastKind.success);
      _leave(_block);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    final args = (widget.type, widget.id);
    final subject = ref.watch(reportSubjectProvider(args));
    final s = subject.value;
    return AppScaffold(
      topBar: TopBar(
        kicker: 'Report a $_what',
        title: 'What’s wrong?',
        highlight: 'wrong',
        subtitle: 'Reports are private. The person is not told who reported them.',
        fallbackRoute: Routes.explore,
      ),
      bottomBar: s == null
          ? null
          : StickyBar(
              child: ContentWidth(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    AppButton(
                      label: 'Send report',
                      variant: AppButtonVariant.sun,
                      tall: true,
                      loading: _busy,
                      onPressed: _reason == null || _busy ? null : () => _send(s),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    const Text('We look at every report within 24 hours.', style: AppText.caption, textAlign: TextAlign.center),
                  ],
                ),
              ),
            ),
      body: AsyncView<ReportSubject>(
        value: subject,
        onRetry: () => ref.invalidate(reportSubjectProvider(args)),
        skeleton: const SkeletonList(count: 5, withAvatar: false),
        builder: (context, s) => ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.mdR,
                      border: Border.all(color: AppColors.line, width: AppSizes.outline),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          if (s.quote?.isNotEmpty ?? false) TextSpan(text: '“${s.quote}” · '),
                          TextSpan(
                            text: s.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      style: AppText.small,
                      maxLines: 6,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const Text('PICK ONE', style: AppText.overline),
                  const SizedBox(height: AppSpacing.sm),
                  for (final r in _reasons) _Reason(label: r, selected: _reason == r, onTap: () => setState(() => _reason = r)),
                  const SizedBox(height: AppSpacing.sm),
                  AppTextField(
                    label: 'Anything else we should know? (optional)',
                    controller: _details,
                    minLines: 3,
                    maxLines: 5,
                    maxLength: 300,
                    textCapitalization: TextCapitalization.sentences,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (!s.alreadyBlocked)
                    SettingsGroup(
                      children: <Widget>[
                        CheckboxListTile(
                          value: _block,
                          controlAffinity: ListTileControlAffinity.leading,
                          title: Text('Also block ${s.name}', style: AppText.bodyStrong),
                          subtitle: const Text('They can’t message you or see your trips', style: AppText.caption),
                          onChanged: (v) => setState(() => _block = v ?? false),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Reason extends StatelessWidget {
  const _Reason({required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: MergeSemantics(
      child: Semantics(
        inMutuallyExclusiveGroup: true,
        checked: selected,
        child: Material(
          color: selected ? AppColors.sunLight : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: AppRadii.mdR,
            side: BorderSide(color: selected ? AppColors.ink : AppColors.track, width: AppSizes.outline),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 52),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.md),
                child: Row(
                  children: <Widget>[
                    AppIcon(
                      selected ? Icons.radio_button_checked_rounded : Icons.radio_button_unchecked_rounded,
                      size: AppSizes.iconLg,
                      color: selected ? AppColors.ink : AppColors.muted,
                    ),
                    const SizedBox(width: AppSpacing.md),
                    Expanded(
                      child: Text(label, style: AppText.small.copyWith(fontWeight: selected ? FontWeight.w700 : FontWeight.w600)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
