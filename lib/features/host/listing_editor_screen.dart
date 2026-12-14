import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/gamification_providers.dart';
import '../common/host_providers.dart';
import 'listings_screen.dart';

/// Create or edit a listing, with the AI listing writer.
class ListingEditorScreen extends ConsumerWidget {
  const ListingEditorScreen({super.key, this.experienceId});

  final String? experienceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(listingDraftProvider(experienceId));
    return AppScaffold(
      topBar: TopBar(title: experienceId == null ? 'New listing' : 'Edit listing', fallbackRoute: Routes.hostListings),
      body: AsyncView<ListingDraft>(
        value: draft,
        onRetry: () => ref.invalidate(listingDraftProvider(experienceId)),
        skeleton: const SkeletonList(count: 6, withAvatar: false),
        builder: (context, d) => _Editor(initial: d),
      ),
    );
  }
}

class _Editor extends ConsumerStatefulWidget {
  const _Editor({required this.initial});

  final ListingDraft initial;

  @override
  ConsumerState<_Editor> createState() => _EditorState();
}

class _EditorState extends ConsumerState<_Editor> {
  final _form = GlobalKey<FormState>();
  late final _title = TextEditingController(text: widget.initial.title);
  late final _summary = TextEditingController(text: widget.initial.summary);
  late final _description = TextEditingController(text: widget.initial.description);
  late final _meeting = TextEditingController(text: widget.initial.meetingPointName);
  late final _price = TextEditingController(text: widget.initial.pricePaise == 0 ? '' : '${widget.initial.pricePaise ~/ 100}');
  late final _notes = TextEditingController();
  late List<String> _inclusions = <String>[...widget.initial.inclusions];
  late final List<String> _bring = <String>[...widget.initial.whatToBring];
  late List<String> _tags = <String>[...widget.initial.tags];
  late String _categoryId = widget.initial.categoryId;
  late String _cityId = widget.initial.cityId;
  late String? _neighbourhoodId = widget.initial.neighbourhoodId;
  late int _duration = widget.initial.durationMinutes;
  late String _difficulty = widget.initial.difficulty;
  late int _group = widget.initial.maxGroupSize;
  late int? _minAge = widget.initial.minAge;
  late int _cancelHours = widget.initial.cancellationHours;
  late bool _beginner = widget.initial.beginnerFriendly;
  late bool _solo = widget.initial.goodForSolo;
  List<String> _missing = const <String>[];
  bool _writing = false;
  bool _saving = false;
  bool _submitting = false;

  @override
  void dispose() {
    for (final c in <TextEditingController>[_title, _summary, _description, _meeting, _price, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  ListingDraft _draft() => ListingDraft(
    experienceId: widget.initial.experienceId,
    title: _title.text.trim(),
    summary: _summary.text.trim(),
    description: _description.text.trim(),
    categoryId: _categoryId,
    cityId: _cityId,
    neighbourhoodId: _neighbourhoodId,
    inclusions: _inclusions,
    whatToBring: _bring,
    tags: _tags,
    durationMinutes: _duration,
    difficulty: _difficulty,
    minAge: _minAge,
    maxGroupSize: _group,
    pricePaise: (int.tryParse(_price.text.replaceAll(',', '').trim()) ?? 0) * 100,
    meetingPointName: _meeting.text.trim(),
    cancellationHours: _cancelHours,
    beginnerFriendly: _beginner,
    goodForSolo: _solo,
  );

  Future<void> _write() async {
    setState(() => _writing = true);
    final r = await ref.read(hostRepositoryProvider).writeListing(_notes.text, categoryId: _categoryId.isEmpty ? null : _categoryId);
    if (!mounted) return;
    setState(() => _writing = false);
    r.fold((s) {
      setState(() {
        _title.text = s.title;
        _summary.text = s.summary;
        _description.text = s.description;
        _inclusions = <String>{..._inclusions, ...s.inclusions}.toList();
        _tags = <String>{..._tags, ...s.tags}.toList();
        _missing = s.missing;
      });
      Toast.show(context, 'Draft written. Check it and make it yours.', kind: ToastKind.success);
    }, (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _save() async {
    setState(() => _saving = true);
    final r = await ref.read(hostRepositoryProvider).saveDraft(_draft());
    if (!mounted) return;
    setState(() => _saving = false);
    r.fold((_) => Toast.show(context, 'Draft saved', kind: ToastKind.success), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _submit() async {
    if (!(_form.currentState?.validate() ?? false)) {
      Toast.show(context, 'A few fields need attention', kind: ToastKind.error);
      return;
    }
    setState(() => _submitting = true);
    final r = await ref.read(hostRepositoryProvider).submit(_draft());
    if (!mounted) return;
    setState(() => _submitting = false);
    r.fold((res) => _showResult(res), (f) => Toast.show(context, f.message, kind: ToastKind.error));
  }

  Future<void> _showResult(SubmitResult res) async {
    await BottomSheetX.show<void>(
      context,
      title: res.liveNow ? 'Your changes are live' : 'Sent for review',
      builder: (ctx) => SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Icon(res.liveNow ? Icons.check_circle_rounded : Icons.hourglass_top_rounded, size: 48, color: res.liveNow ? AppColors.success : AppColors.link),
              const SizedBox(height: AppSpacing.md),
              Text(res.etaLabel, style: AppText.title, textAlign: TextAlign.center),
              const SizedBox(height: AppSpacing.sm),
              Text(
                res.liveNow
                    ? 'Small edits go live straight away. Our team may still look at them later.'
                    : 'While it’s in review, the current live version stays bookable.',
                style: AppText.bodyMuted,
                textAlign: TextAlign.center,
              ),
              if (res.flags.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppSpacing.lg),
                const Text('Our checker noticed', style: AppText.title),
                const SizedBox(height: AppSpacing.xs),
                for (final f in res.flags)
                  Padding(
                    padding: const EdgeInsets.only(top: AppSpacing.xs),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Icon(
                          f['severity'] == 'warn' ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                          size: 18,
                          color: f['severity'] == 'warn' ? AppColors.danger : AppColors.link,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(child: Text('${f['label'] ?? f['code']}', style: AppText.small)),
                      ],
                    ),
                  ),
                const SizedBox(height: AppSpacing.xs),
                const Text('These don’t block review. A person makes the final call.', style: AppText.caption),
              ],
              const SizedBox(height: AppSpacing.xl),
              AppButton(label: 'Back to listings', onPressed: () => Navigator.of(ctx).pop()),
            ],
          ),
        ),
      ),
    );
    if (mounted) context.go(Routes.hostListings);
  }

  @override
  Widget build(BuildContext context) {
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final cities = (ref.watch(citiesProvider).value ?? const <City>[]).where((c) => c.isLive).toList();
    final hoods = _cityId.isEmpty ? const <Neighbourhood>[] : (ref.watch(neighbourhoodMapProvider(_cityId)).value?.neighbourhoods ?? const <Neighbourhood>[]);
    final listing = (ref.watch(hostListingsProvider).value ?? const <ListingVm>[]).where((l) => l.experience.id == widget.initial.experienceId).firstOrNull;
    final price = (int.tryParse(_price.text.replaceAll(',', '').trim()) ?? 0) * 100;
    return Form(
      key: _form,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.huge),
        children: <Widget>[
          ContentWidth(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                if (listing != null) ...<Widget>[
                  Align(
                    alignment: Alignment.centerLeft,
                    child: StatusPill(label: listing.statusLabel, color: ListingsScreen.statusColor(listing.experience.status)),
                  ),
                  const SizedBox(height: AppSpacing.md),
                ],
                AppCard(
                  color: AppColors.skyLight,
                  shadow: false,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      const Row(
                        children: <Widget>[
                          Icon(Icons.auto_awesome_rounded),
                          SizedBox(width: AppSpacing.sm),
                          Expanded(child: Text('AI listing writer', style: AppText.title)),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      const Text('Jot down what happens, where you meet and what’s special. We’ll write a draft you can edit.', style: AppText.small),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: '',
                        controller: _notes,
                        hint: 'e.g. 3 hour sunrise walk through Worli Koliwada, meet at the bus stop, fish market, tea with a Koli family…',
                        maxLines: 5,
                        minLines: 3,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      AppButton(
                        label: _writing ? 'Writing…' : 'Write it for me',
                        icon: Icons.auto_awesome_rounded,
                        loading: _writing,
                        onPressed: _writing ? null : _write,
                      ),
                      if (_missing.isNotEmpty) ...<Widget>[
                        const SizedBox(height: AppSpacing.md),
                        Text('Still missing', style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
                        for (final m in _missing)
                          Row(
                            children: <Widget>[
                              const Icon(Icons.error_outline_rounded, size: 16, color: AppColors.danger),
                              const SizedBox(width: AppSpacing.xs),
                              Expanded(child: Text(m, style: AppText.small)),
                            ],
                          ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),
                const Text('Basics', style: AppText.h3),
                const SizedBox(height: AppSpacing.md),
                AppTextField(label: 'Title', controller: _title, maxLength: 80, validator: (v) => (v ?? '').trim().length < 5 ? 'At least 5 characters' : null),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'One-line summary',
                  controller: _summary,
                  maxLength: 140,
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Add a summary' : null,
                ),
                const SizedBox(height: AppSpacing.sm),
                AppTextField(
                  label: 'Description',
                  controller: _description,
                  maxLines: 8,
                  minLines: 4,
                  maxLength: 2000,
                  validator: (v) => (v ?? '').trim().length < 80 ? 'Describe it in at least 80 characters' : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                const _Label('Category'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final c in categories)
                      AppChip(label: c.name, icon: AppIcons.of(c.icon), selected: c.id == _categoryId, onTap: () => setState(() => _categoryId = c.id)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                const _Label('City'),
                Wrap(
                  spacing: AppSpacing.sm,
                  runSpacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final c in cities)
                      AppChip(
                        label: c.name,
                        selected: c.id == _cityId,
                        onTap: () => setState(() {
                          _cityId = c.id;
                          _neighbourhoodId = null;
                        }),
                      ),
                  ],
                ),
                if (hoods.isNotEmpty) ...<Widget>[
                  const SizedBox(height: AppSpacing.lg),
                  const _Label('Neighbourhood'),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: <Widget>[
                      for (final n in hoods) AppChip(label: n.name, selected: n.id == _neighbourhoodId, onTap: () => setState(() => _neighbourhoodId = n.id)),
                    ],
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Meeting point',
                  controller: _meeting,
                  hint: 'e.g. Worli Koliwada bus stop, near the fort gate',
                  validator: (v) => (v ?? '').trim().length < 5 ? 'Add an exact meeting point' : null,
                ),
                const SizedBox(height: AppSpacing.xl),
                const Text('Details', style: AppText.h3),
                const SizedBox(height: AppSpacing.md),
                _Stepper(
                  label: 'Duration',
                  value: _duration,
                  step: 30,
                  min: 30,
                  max: 720,
                  format: (v) => v % 60 == 0 ? '${v ~/ 60} h' : '${v ~/ 60} h ${v % 60} min',
                  onChanged: (v) => setState(() => _duration = v),
                ),
                _Stepper(label: 'Max group size', value: _group, step: 1, min: 1, max: 40, format: (v) => '$v', onChanged: (v) => setState(() => _group = v)),
                _Stepper(
                  label: 'Minimum age',
                  value: _minAge ?? 0,
                  step: 1,
                  min: 0,
                  max: 21,
                  format: (v) => v == 0 ? 'Any age' : '$v+',
                  onChanged: (v) => setState(() => _minAge = v == 0 ? null : v),
                ),
                const SizedBox(height: AppSpacing.md),
                const _Label('Difficulty'),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final (k, label) in <(String, String)>[('easy', 'Easy'), ('moderate', 'Moderate'), ('hard', 'Hard')])
                      AppChip(label: label, selected: _difficulty == k, onTap: () => setState(() => _difficulty = k)),
                  ],
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: 'Price per person (₹)',
                  controller: _price,
                  prefixText: '₹ ',
                  keyboardType: TextInputType.number,
                  inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(6)],
                  onChanged: (_) => setState(() {}),
                  helper: price > 0 ? 'Guests pay ${Money.format(price)}. You see your earning after commission on the Earnings tab.' : null,
                  validator: (v) => (int.tryParse(v ?? '') ?? 0) < 100 ? 'At least ₹100' : null,
                ),
                const SizedBox(height: AppSpacing.lg),
                _ListField(label: 'What’s included', items: _inclusions, hint: 'e.g. Chai and snacks', onChanged: (l) => setState(() => _inclusions = l)),
                _ListField(
                  label: 'What to bring',
                  items: _bring,
                  hint: 'e.g. Comfortable shoes',
                  onChanged: (l) => setState(
                    () => _bring
                      ..clear()
                      ..addAll(l),
                  ),
                ),
                _ListField(label: 'Tags', items: _tags, hint: 'e.g. sunrise', onChanged: (l) => setState(() => _tags = l)),
                const SizedBox(height: AppSpacing.sm),
                const _Label('Free cancellation until'),
                Wrap(
                  spacing: AppSpacing.sm,
                  children: <Widget>[
                    for (final h in <int>[24, 48, 72])
                      AppChip(label: '$h h before', selected: _cancelHours == h, onTap: () => setState(() => _cancelHours = h)),
                  ],
                ),
                const SizedBox(height: AppSpacing.md),
                ToggleRow(title: 'Beginner friendly', value: _beginner, onChanged: (v) => setState(() => _beginner = v)),
                ToggleRow(title: 'Good for solo travellers', value: _solo, onChanged: (v) => setState(() => _solo = v)),
                const SizedBox(height: AppSpacing.xl),
                AppButton(label: 'Submit for review', loading: _submitting, onPressed: _submitting || _saving ? null : _submit),
                const SizedBox(height: AppSpacing.sm),
                AppButton.secondary(label: 'Save draft', loading: _saving, onPressed: _submitting || _saving ? null : _save),
                const SizedBox(height: AppSpacing.md),
                const Text(
                  'New listings are reviewed by a person (usually under 12 hours). Small wording or photo changes go live straight away.',
                  style: AppText.caption,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Text(text, style: AppText.small.copyWith(fontWeight: FontWeight.w700)),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.label,
    required this.value,
    required this.step,
    required this.min,
    required this.max,
    required this.format,
    required this.onChanged,
  });

  final String label;
  final int value;
  final int step;
  final int min;
  final int max;
  final String Function(int) format;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
      child: Row(
        children: <Widget>[
          Expanded(child: Text(label, style: AppText.body)),
          AppIconButton(icon: Icons.remove_rounded, label: 'Less $label', onPressed: value - step < min ? null : () => onChanged(value - step)),
          SizedBox(
            width: 88,
            child: Text(format(value), style: AppText.bodyStrong, textAlign: TextAlign.center),
          ),
          AppIconButton(icon: Icons.add_rounded, label: 'More $label', onPressed: value + step > max ? null : () => onChanged(value + step)),
        ],
      ),
    );
  }
}

/// Editable list of short strings shown as removable chips.
class _ListField extends StatefulWidget {
  const _ListField({required this.label, required this.items, required this.hint, required this.onChanged});

  final String label;
  final List<String> items;
  final String hint;
  final ValueChanged<List<String>> onChanged;

  @override
  State<_ListField> createState() => _ListFieldState();
}

class _ListFieldState extends State<_ListField> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add() {
    final t = _c.text.trim();
    if (t.isEmpty || widget.items.contains(t)) return;
    widget.onChanged(<String>[...widget.items, t]);
    _c.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Label(widget.label),
          if (widget.items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final i in widget.items)
                    InputChip(
                      label: Text(i, style: AppText.chip.copyWith(color: AppColors.ink)),
                      onDeleted: () => widget.onChanged(<String>[...widget.items]..remove(i)),
                      deleteButtonTooltipMessage: 'Remove $i',
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.line),
                      shape: const StadiumBorder(),
                    ),
                ],
              ),
            ),
          Row(
            children: <Widget>[
              Expanded(
                child: AppTextField(label: '', controller: _c, hint: widget.hint, textInputAction: TextInputAction.done, onSubmitted: (_) => _add()),
              ),
              const SizedBox(width: AppSpacing.sm),
              AppIconButton(icon: Icons.add_rounded, label: 'Add to ${widget.label}', filled: true, onPressed: _add),
            ],
          ),
        ],
      ),
    );
  }
}
