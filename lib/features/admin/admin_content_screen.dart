import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/ids.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/admin_providers.dart';
import 'admin_page.dart';

/// FAQ articles and legal documents, edited in Markdown with live preview.
/// Publishing a legal document creates a new version users must accept.
class AdminContentScreen extends ConsumerStatefulWidget {
  const AdminContentScreen({super.key});

  @override
  ConsumerState<AdminContentScreen> createState() => _AdminContentScreenState();
}

class _AdminContentScreenState extends ConsumerState<AdminContentScreen> {
  bool _legal = false;

  static String legalName(LegalDocType t) => switch (t) {
    LegalDocType.terms => 'Terms of use',
    LegalDocType.privacy => 'Privacy policy',
    LegalDocType.cancellation => 'Cancellation policy',
    LegalDocType.community => 'Community rules',
  };

  Future<void> _editFaq(FaqArticle? a, List<String> topics) async {
    final saved = await BottomSheetX.show<bool>(
      context,
      title: a == null ? 'New FAQ' : 'Edit FAQ',
      builder: (_) => _FaqSheet(initial: a, topics: topics),
    );
    if (saved == true && mounted) {
      ref.invalidate(adminFaqsProvider);
      Toast.show(context, 'FAQ saved', kind: ToastKind.success);
    }
  }

  Future<void> _editLegal(LegalDocType type, LegalDocument? current) async {
    final saved = await BottomSheetX.show<bool>(
      context,
      title: legalName(type),
      builder: (_) => _LegalSheet(type: type, current: current),
    );
    if (saved == true && mounted) {
      ref.invalidate(adminLegalProvider);
      Toast.show(context, 'New version published. Users will be asked to accept it.', kind: ToastKind.success);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminPage(
      title: 'FAQs and legal',
      actions: <Widget>[
        if (!_legal)
          AppIconButton(
            icon: Icons.add_rounded,
            label: 'New FAQ',
            onPressed: () => _editFaq(null, ref.read(adminFaqsProvider).value?.topics.keys.toList() ?? const <String>[]),
          ),
      ],
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          ChipRow(
            children: <Widget>[
              AppChip(label: 'FAQs', selected: !_legal, onTap: () => setState(() => _legal = false)),
              AppChip(label: 'Legal documents', selected: _legal, onTap: () => setState(() => _legal = true)),
            ],
          ),
          Expanded(child: _legal ? _legalList() : _faqList()),
        ],
      ),
    );
  }

  Widget _faqList() {
    final help = ref.watch(adminFaqsProvider);
    return AsyncView<HelpCenterVm>(
      value: help,
      onRetry: () => ref.invalidate(adminFaqsProvider),
      skeleton: const SkeletonList(count: 6, withAvatar: false),
      builder: (context, h) => AdminBody(
        children: <Widget>[
          for (final e in h.topics.entries) ...<Widget>[
            SectionHeader(
              title: e.key,
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            ),
            for (final a in e.value)
              AdminRow(
                title: a.title,
                subtitle: '👍 ${a.helpfulYes} · 👎 ${a.helpfulNo} · updated ${a.updatedAt.longDate}',
                pills: <Widget>[if (a.isPopular) const StatusPill(label: 'Popular', color: AppColors.sunLight)],
                onTap: () => _editFaq(a, h.topics.keys.toList()),
              ),
            const SizedBox(height: AppSpacing.md),
          ],
        ],
      ),
    );
  }

  Widget _legalList() {
    final docs = ref.watch(adminLegalProvider);
    return AsyncView<List<LegalDocument>>(
      value: docs,
      onRetry: () => ref.invalidate(adminLegalProvider),
      skeleton: const SkeletonList(count: 4, withAvatar: false),
      builder: (context, list) => AdminBody(
        children: <Widget>[
          for (final t in LegalDocType.values)
            () {
              final d = list.where((d) => d.type == t).firstOrNull;
              return AdminRow(
                leading: const AppIcon(Icons.gavel_rounded),
                title: legalName(t),
                subtitle: d == null ? 'Not published' : 'Version ${d.version} · published ${d.publishedAt.longDate}',
                onTap: () => _editLegal(t, d),
              );
            }(),
        ],
      ),
    );
  }
}

/// Markdown editor with a Preview toggle.
class _MarkdownEditor extends StatefulWidget {
  const _MarkdownEditor({required this.controller, required this.label});

  final TextEditingController controller;
  final String label;

  @override
  State<_MarkdownEditor> createState() => _MarkdownEditorState();
}

class _MarkdownEditorState extends State<_MarkdownEditor> {
  bool _preview = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Wrap(
          spacing: AppSpacing.sm,
          children: <Widget>[
            AppChip(label: 'Write', selected: !_preview, onTap: () => setState(() => _preview = false)),
            AppChip(label: 'Preview', selected: _preview, onTap: () => setState(() => _preview = true)),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        if (_preview)
          Container(
            constraints: const BoxConstraints(minHeight: 160),
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              border: Border.all(color: AppColors.line),
              borderRadius: AppRadii.mdR,
            ),
            child: MarkdownText(widget.controller.text),
          )
        else
          AppTextField(label: widget.label, controller: widget.controller, maxLines: 14, minLines: 8, hint: '**bold**, - bullets, # headings'),
      ],
    );
  }
}

class _FaqSheet extends ConsumerStatefulWidget {
  const _FaqSheet({required this.initial, required this.topics});

  final FaqArticle? initial;
  final List<String> topics;

  @override
  ConsumerState<_FaqSheet> createState() => _FaqSheetState();
}

class _FaqSheetState extends ConsumerState<_FaqSheet> {
  late final _title = TextEditingController(text: widget.initial?.title ?? '');
  late final _body = TextEditingController(text: widget.initial?.bodyMd ?? '');
  late String _topic = widget.initial?.topic ?? (widget.topics.isEmpty ? 'Bookings' : widget.topics.first);
  late bool _popular = widget.initial?.isPopular ?? false;
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final now = ref.read(clockProvider).now();
    final base = widget.initial;
    final a = FaqArticle(
      id: base?.id ?? Ids.uuid(),
      topic: _topic,
      title: _title.text.trim(),
      bodyMd: _body.text.trim(),
      actionLabel: base?.actionLabel,
      actionDeepLink: base?.actionDeepLink,
      relatedIds: base?.relatedIds ?? const <String>[],
      isPopular: _popular,
      helpfulYes: base?.helpfulYes ?? 0,
      helpfulNo: base?.helpfulNo ?? 0,
      updatedAt: now,
    );
    setState(() => _busy = true);
    final r = await ref.read(adminRepositoryProvider).saveFaq(a);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) => Navigator.of(context).pop(true), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[for (final t in widget.topics) AppChip(label: t, selected: _topic == t, onTap: () => setState(() => _topic = t))],
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(label: 'Question', controller: _title),
            const SizedBox(height: AppSpacing.md),
            _MarkdownEditor(controller: _body, label: 'Answer'),
            ToggleRow(title: 'Show in popular', value: _popular, onChanged: (v) => setState(() => _popular = v)),
            const SizedBox(height: AppSpacing.md),
            AppButton(label: 'Save', loading: _busy, onPressed: _busy ? null : _save),
          ],
        ),
      ),
    );
  }
}

class _LegalSheet extends ConsumerStatefulWidget {
  const _LegalSheet({required this.type, required this.current});

  final LegalDocType type;
  final LegalDocument? current;

  @override
  ConsumerState<_LegalSheet> createState() => _LegalSheetState();
}

class _LegalSheetState extends ConsumerState<_LegalSheet> {
  late final _title = TextEditingController(text: widget.current?.title ?? _AdminContentScreenState.legalName(widget.type));
  late final _body = TextEditingController(text: widget.current?.bodyMd ?? '');
  bool _busy = false;

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    final ok = await ConfirmDialog.show(
      context,
      title: 'Publish version ${(widget.current?.version ?? 0) + 1}?',
      message: 'Every user will be asked to accept the new version next time they open the app.',
      confirmLabel: 'Publish',
    );
    if (!ok || !mounted) return;
    setState(() => _busy = true);
    final r = await ref.read(adminRepositoryProvider).publishLegal(widget.type, _title.text.trim(), _body.text.trim());
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold((_) => Navigator.of(context).pop(true), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (widget.current != null) Text('Current: version ${widget.current!.version}', style: AppText.caption),
            const SizedBox(height: AppSpacing.sm),
            AppTextField(label: 'Title', controller: _title),
            const SizedBox(height: AppSpacing.md),
            _MarkdownEditor(controller: _body, label: 'Document'),
            const SizedBox(height: AppSpacing.lg),
            AppButton(label: 'Publish new version', loading: _busy, onPressed: _busy ? null : _publish),
          ],
        ),
      ),
    );
  }
}
