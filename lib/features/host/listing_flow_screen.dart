import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/money.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../domain/discovery/ranking.dart';
import '../../domain/hosts/onboarding_steps.dart';
import '../../domain/pricing/pricing_engine.dart';
import '../../domain/refunds/cancellation_policy.dart';
import '../../domain/travel/meeting_spot.dart';
import '../../domain/travel/travel_time.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/customer_providers.dart';
import '../common/host_providers.dart';
import '../common/listing_tags.dart';
import '../discover/meeting_map.dart';
import '../passport/data/device_check_in.dart';
import '../passport/domain/area_quest.dart';
import '../passport/passport_providers.dart';
import 'maps_link.dart';

/// Create or edit a listing in four steps: basics, words (with the AI
/// writer), photos and details, price and rules.
class ListingFlowScreen extends ConsumerWidget {
  const ListingFlowScreen({super.key, this.experienceId, this.step});

  final String? experienceId;

  /// Opens this step. Otherwise it carries on where the host left off.
  final int? step;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final draft = ref.watch(listingDraftProvider(experienceId));
    final d = draft.value;
    if (d != null) return _Flow(key: ValueKey<String?>(experienceId), initial: d, step: (step ?? d.draftStep).clamp(1, ListingDraft.steps));
    return AppScaffold(
      topBar: TopBar(title: experienceId == null ? 'New listing' : 'Edit listing', fallbackRoute: Routes.hostListings),
      body: AsyncView<ListingDraft>(
        value: draft,
        onRetry: () => ref.invalidate(listingDraftProvider(experienceId)),
        skeleton: const SkeletonList(count: 6, withAvatar: false),
        builder: (_, _) => const SizedBox.shrink(),
      ),
    );
  }
}

class _Flow extends ConsumerStatefulWidget {
  const _Flow({super.key, required this.initial, required this.step});

  final ListingDraft initial;
  final int step;

  @override
  ConsumerState<_Flow> createState() => _FlowState();
}

class _FlowState extends ConsumerState<_Flow> {
  late int _step = widget.step;
  late String? _id = widget.initial.experienceId;
  late final _title = TextEditingController(text: widget.initial.title);
  late final _summary = TextEditingController(text: widget.initial.summary);
  late final _description = TextEditingController(text: widget.initial.description);
  late final _safety = TextEditingController(text: widget.initial.safetyNotes);
  late final _soloSafety = TextEditingController(text: widget.initial.soloSafetyNotes);
  late final _price = TextEditingController(text: '${widget.initial.pricePaise ~/ Money.paisePerRupee}');
  final _notes = TextEditingController();
  late String _meeting = widget.initial.meetingPointName;
  late Spot? _spot = widget.initial.meetingSpot;
  late List<String> _inclusions = <String>[...widget.initial.inclusions];
  late List<String> _bring = <String>[...widget.initial.whatToBring];
  late List<String> _tags = <String>[...widget.initial.tags];
  late List<String> _photos = <String>[...widget.initial.photoUrls];
  late String _categoryId = widget.initial.categoryId;
  late String? _hoodId = widget.initial.neighbourhoodId;
  late int _duration = widget.initial.durationMinutes;
  late String _difficulty = widget.initial.difficulty;
  late int _group = widget.initial.maxGroupSize;
  late int? _minAge = widget.initial.minAge;
  late int _cancelHours = widget.initial.cancellationHours;
  late bool _canCancel = widget.initial.allowCancellation;
  late bool _canMove = widget.initial.allowDateChange;
  late bool _beginner = widget.initial.beginnerFriendly;
  late bool _solo = widget.initial.goodForSolo;
  List<String> _missing = const <String>[];
  bool _writing = false;
  bool _busy = false;
  bool _dirty = false;

  ListingDraft get _initial => widget.initial;

  @override
  void initState() {
    super.initState();
    for (final c in _controllers) {
      c.addListener(() => _dirty = true);
    }
    _price.addListener(() => setState(() {}));
  }

  List<TextEditingController> get _controllers => <TextEditingController>[_title, _summary, _description, _safety, _soloSafety, _price];

  @override
  void dispose() {
    for (final c in <TextEditingController>[..._controllers, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  void _set(VoidCallback f) => setState(() {
    f();
    _dirty = true;
  });

  int get _pricePaise => (int.tryParse(_price.text) ?? 0) * Money.paisePerRupee;

  ListingDraft _draft({int? nextStep}) => ListingDraft(
    experienceId: _id,
    title: _title.text.trim(),
    summary: _summary.text.trim(),
    description: _description.text.trim(),
    categoryId: _categoryId,
    cityId: _initial.cityId,
    neighbourhoodId: _hoodId,
    inclusions: _inclusions,
    whatToBring: _bring,
    tags: _tags,
    durationMinutes: _duration,
    difficulty: _difficulty,
    minAge: _minAge,
    maxGroupSize: _group,
    pricePaise: _pricePaise,
    meetingPointName: _meeting,
    meetingSpot: _spot,
    cancellationHours: _cancelHours,
    allowCancellation: _canCancel,
    allowDateChange: _canMove,
    beginnerFriendly: _beginner,
    goodForSolo: _solo,
    safetyNotes: _safety.text.trim(),
    soloSafetyNotes: _soloSafety.text.trim(),
    rainPlan: null,
    photoUrls: _photos,
    draftStep: nextStep ?? _step,
    status: _initial.status,
    hasLiveVersion: _initial.hasLiveVersion,
  );

  int _minPrice() => ref.read(categoriesProvider).value?.where((c) => c.id == _categoryId).firstOrNull?.minPricePaise ?? 0;

  /// What's missing on this step, in words for the host.
  String? _problem() => switch (_step) {
    1 when _title.text.trim().length < 5 => 'Give it a title of at least 5 letters.',
    1 when _meeting.trim().length < 5 => 'Add where guests meet.',
    1 when _spot == null && !_initial.hasLiveVersion => 'Set the exact spot where guests meet.',
    2 when _summary.text.trim().isEmpty => 'Add a one-line summary.',
    2 when _description.text.trim().length < 60 => 'Describe it in a few sentences.',
    3 when !_initial.hasLiveVersion && _photos.length < ListingDraft.minPhotos => 'Add at least ${ListingDraft.minPhotos} photos. You have ${_photos.length}.',
    4 when _pricePaise < _minPrice() => 'The lowest price here is ${Money.format(_minPrice())}.',
    _ => null,
  };

  void _error(String message) => Toast.show(context, message, kind: ToastKind.error);

  Future<void> _next() async {
    final problem = _problem();
    if (problem != null) return _error(problem);
    if (_step == ListingDraft.steps) return _submit();
    if (_initial.savesAsYouGo && !await _save(_step + 1)) return;
    if (mounted) setState(() => _step++);
  }

  Future<bool> _save(int nextStep) async {
    setState(() => _busy = true);
    final r = await ref.read(hostRepositoryProvider).saveDraft(_draft(nextStep: nextStep));
    if (!mounted) return false;
    setState(() => _busy = false);
    return r.fold(
      (e) {
        _id = e.id;
        _dirty = false;
        return true;
      },
      (f) {
        _error(f.message);
        return false;
      },
    );
  }

  Future<void> _submit() async {
    setState(() => _busy = true);
    final r = await ref.read(hostRepositoryProvider).submit(_draft());
    if (!mounted) return;
    setState(() => _busy = false);
    final res = r.valueOrNull;
    if (res == null) return _error(r.failureOrNull!.message);
    _dirty = false;
    await BottomSheetX.show<void>(
      context,
      title: res.liveNow ? 'Your changes are live' : 'Sent for review',
      builder: (_) => _Result(res: res, hasLiveVersion: _initial.hasLiveVersion),
    );
    if (!mounted) return;
    final steps = ref.read(myHostProvider).value?.onboardingSteps ?? const <String, bool>{};
    context.go(OnboardingSteps.next(steps) == null ? Routes.hostListings : Routes.hostNextSteps);
  }

  Future<void> _back() async {
    if (_step > 1) return setState(() => _step--);
    if (_dirty) {
      final ok = await ConfirmDialog.show(
        context,
        title: 'Leave without saving?',
        message: _initial.savesAsYouGo ? 'What you changed on this step isn’t saved yet.' : 'Your changes aren’t saved until you submit them.',
        confirmLabel: 'Leave',
        cancelLabel: 'Stay',
        destructive: true,
      );
      if (!ok || !mounted) return;
    }
    if (context.canPop()) {
      context.pop();
    } else {
      context.go(Routes.hostListings);
    }
  }

  Future<void> _write() async {
    FocusScope.of(context).unfocus();
    setState(() => _writing = true);
    final r = await ref.read(hostRepositoryProvider).writeListing(_notes.text, categoryId: _categoryId);
    if (!mounted) return;
    setState(() => _writing = false);
    r.fold((s) {
      _set(() {
        _title.text = s.title;
        _summary.text = s.summary;
        _description.text = s.description;
        _inclusions = <String>{..._inclusions, ...s.inclusions}.toList();
        _tags = <String>{..._tags, ...s.tags}.toList();
        _missing = s.missing;
      });
      Toast.show(context, 'Draft written. Check it and make it yours.', kind: ToastKind.success);
    }, (f) => _error(f.message));
  }

  Future<void> _addPhotos() async {
    if (kIsWeb) {
      Toast.show(context, 'Photo upload works in the mobile app.');
      return;
    }
    try {
      final files = await ImagePicker().pickMultiImage(maxWidth: 1600, imageQuality: 80);
      if (files.isEmpty || !mounted) return;
      final room = ListingDraft.maxPhotos - _photos.length;
      _set(() => _photos = <String>[..._photos, for (final f in files.take(room)) Uri.file(f.path).toString()]);
      if (files.length > room) Toast.show(context, 'Up to ${ListingDraft.maxPhotos} photos. We added the first $room.');
    } on PlatformException {
      if (mounted) _error('Allow photo access in Settings to add photos.');
    }
  }

  Future<void> _photoMenu(int i) async {
    final action = await BottomSheetX.show<String>(
      context,
      title: 'Photo ${i + 1}',
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.sm,
          children: <Widget>[
            if (i > 0) AppButton(label: 'Make it the cover', onPressed: () => Navigator.of(ctx).pop('cover')),
            AppButton.danger(label: 'Remove photo', onPressed: () => Navigator.of(ctx).pop('remove')),
          ],
        ),
      ),
    );
    if (action == null || !mounted) return;
    _set(() {
      final p = _photos.removeAt(i);
      if (action == 'cover') _photos.insert(0, p);
    });
  }

  Future<void> _editMeeting(List<Neighbourhood> hoods) async {
    final City city;
    try {
      city = (await ref.read(citiesProvider.future)).firstWhere((c) => c.id == _initial.cityId);
    } on Object {
      if (mounted) Toast.show(context, 'Couldn’t load your city. Try again.', kind: ToastKind.error);
      return;
    }
    if (!mounted) return;
    final r = await BottomSheetX.show<(String, String?, Spot?)>(
      context,
      title: 'Where do guests meet?',
      builder: (_) => _MeetingSheet(name: _meeting, hoodId: _hoodId, hoods: hoods, spot: _spot, city: city, spotNeeded: !_initial.hasLiveVersion),
    );
    if (r == null || !mounted) return;
    _set(() {
      _meeting = r.$1;
      _hoodId = r.$2;
      _spot = r.$3;
    });
  }

  @override
  Widget build(BuildContext context) {
    final (title, highlight, subtitle, next) = switch (_step) {
      1 => ('The basics', 'basics', 'Takes about 2 minutes. You can change all of this later.', 'Next · describe it'),
      2 => ('Tell us in your own words', 'own words', 'Rough notes are fine. We’ll turn them into a listing.', 'Looks good · Next'),
      3 => ('Show it off', 'off', 'Use real photos from your own sessions.', 'Next · price and rules'),
      _ => ('Price and rules', 'rules', 'Guests see one price. No hidden fees.', 'Submit for review'),
    };
    final last = _step == ListingDraft.steps;
    return PopScope(
      canPop: _step == 1 && !_dirty,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: AppScaffold(
        topBar: TopBar(
          kicker: '${_initial.experienceId == null ? 'New listing' : 'Edit listing'} · Step $_step of ${ListingDraft.steps}',
          title: title,
          highlight: highlight,
          subtitle: subtitle,
          onBack: _back,
        ),
        bottomBar: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            AppButton(
              label: next,
              variant: last ? AppButtonVariant.sun : AppButtonVariant.primary,
              loading: _busy,
              onPressed: _busy || _writing ? null : _next,
            ),
            if (last) ...<Widget>[
              const SizedBox(height: AppSpacing.sm),
              Text(
                _initial.hasLiveVersion
                    ? 'Small edits go live straight away. Bigger ones are checked first.'
                    : 'Our team replies in 1 to 2 days. Add dates once it’s approved.',
                style: AppText.caption,
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
        body: ListView(
          key: ValueKey<int>(_step),
          padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xxl),
          children: <Widget>[
            ContentWidth(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  StepBar(done: _step, total: ListingDraft.steps),
                  const SizedBox(height: AppSpacing.xl),
                  ...switch (_step) {
                    1 => _basics(),
                    2 => _words(),
                    3 => _details(),
                    _ => _rules(),
                  },
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static const _gap = SizedBox(height: AppSpacing.xl);

  Widget _wrap(List<Widget> chips) => Wrap(spacing: AppSpacing.sm, runSpacing: AppSpacing.sm, children: chips);

  void _toggle(List<String> list, String v) => list.contains(v) ? list.remove(v) : list.add(v);

  // ---------------------------------------------------------------- step 1

  static const List<(int, String)> _durations = <(int, String)>[(120, '2 hrs'), (180, '3 hrs'), (300, 'Half day'), (480, 'Full day'), (1440, 'Overnight')];

  static String _hours(int minutes) => minutes % 60 == 0 ? '${minutes ~/ 60} hrs' : '${minutes ~/ 60} h ${minutes % 60} min';

  List<Widget> _basics() {
    final categories = ref.watch(categoriesProvider).value ?? const <ExperienceCategory>[];
    final hoods = ref.watch(neighbourhoodsProvider(_initial.cityId)).value ?? const <Neighbourhood>[];
    final hood = hoods.where((h) => h.id == _hoodId).firstOrNull;
    return <Widget>[
      const _Label('What kind of experience?'),
      _wrap(<Widget>[for (final c in categories) AppChip(label: c.name, selected: c.id == _categoryId, onTap: () => _set(() => _categoryId = c.id))]),
      _gap,
      AppTextField(
        label: 'Working title',
        controller: _title,
        maxLength: 80,
        hint: 'e.g. Koli village sunrise walk',
        textCapitalization: TextCapitalization.sentences,
      ),
      const SizedBox(height: AppSpacing.md),
      const _Label('Where do guests meet?', 'Guests see this on your listing, so pick a public place'),
      AppCard(
        border: Border.all(width: AppSizes.outline),
        shadow: false,
        child: Row(
          children: <Widget>[
            const IconTile(Icons.place_rounded, size: 48),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(_meeting.isEmpty ? 'No meeting point yet' : _meeting, style: AppText.title),
                  if (hood != null) Text(hood.name, style: AppText.caption),
                  if (_meeting.isNotEmpty) Text(_spot == null ? 'Exact spot not set yet' : 'Exact spot set', style: AppText.caption),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            AppButton.secondary(label: _meeting.isEmpty ? 'Add' : 'Change', size: AppButtonSize.small, expand: false, onPressed: () => _editMeeting(hoods)),
          ],
        ),
      ),
      _gap,
      const _Label('How long is it?'),
      _wrap(<Widget>[
        if (!_durations.any((d) => d.$1 == _duration)) AppChip(label: _hours(_duration), selected: true, onTap: () {}),
        for (final (m, label) in _durations) AppChip(label: label, selected: _duration == m, onTap: () => _set(() => _duration = m)),
      ]),
      const SizedBox(height: AppSpacing.lg),
      AppCard(
        child: _Stepper(label: 'Max guests per session', value: _group, min: 2, max: 40, onChanged: (v) => _set(() => _group = v)),
      ),
      _gap,
      const _Label('Good for', 'Pick any that are true. Guests see these on your listing.'),
      _wrap(<Widget>[
        AppChip(label: 'Great for solo', selected: _solo, onTap: () => _set(() => _solo = !_solo)),
        AppChip(label: 'Beginner friendly', selected: _beginner, onTap: () => _set(() => _beginner = !_beginner)),
        for (final t in ListingTags.goodFor)
          AppChip(label: t[0].toUpperCase() + t.substring(1), selected: _tags.contains(t), onTap: () => _set(() => _toggle(_tags, t))),
      ]),
      _gap,
      const _Label('How hard is it?'),
      _wrap(<Widget>[
        for (final (k, label) in const <(String, String)>[('easy', 'Easy'), ('moderate', 'Moderate'), ('hard', 'Hard')])
          AppChip(label: label, selected: _difficulty == k, onTap: () => _set(() => _difficulty = k)),
      ]),
      _gap,
      const _Label('Minimum age'),
      _wrap(<Widget>[
        for (final (age, label) in const <(int?, String)>[(null, 'Any age'), (12, '12+'), (16, '16+'), (18, '18+'), (21, '21+')])
          AppChip(label: label, selected: _minAge == age, onTap: () => _set(() => _minAge = age)),
      ]),
    ];
  }

  // ---------------------------------------------------------------- step 2

  List<Widget> _words() => <Widget>[
    AppTextField(
      label: 'Your notes',
      controller: _notes,
      hint: 'morning walk koliwada, fish market, old fort, breakfast at my aunty’s house. 3 hrs. max 12. easy',
      minLines: 3,
      maxLines: 6,
      textInputAction: TextInputAction.newline,
    ),
    const SizedBox(height: AppSpacing.md),
    Align(
      alignment: Alignment.centerLeft,
      child: AppButton(
        variant: AppButtonVariant.violet,
        label: 'Write it for me',
        icon: Icons.auto_awesome_rounded,
        expand: false,
        loading: _writing,
        onPressed: _writing ? null : _write,
      ),
    ),
    if (_missing.isNotEmpty) ...<Widget>[
      const SizedBox(height: AppSpacing.md),
      InfoNote('Worth adding: ${_missing.join(' · ')}', icon: Icons.lightbulb_outline_rounded),
    ],
    const SizedBox(height: AppSpacing.lg),
    AppCard(
      pop: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Align(
            alignment: Alignment.centerLeft,
            child: Sticker('Your draft · tap to edit', color: AppColors.violetLight),
          ),
          const SizedBox(height: AppSpacing.md),
          AppTextField(label: 'Title', controller: _title, maxLength: 80, textCapitalization: TextCapitalization.sentences),
          AppTextField(label: 'One-line summary', controller: _summary, maxLength: 140, maxLines: 2, textCapitalization: TextCapitalization.sentences),
          AppTextField(
            label: 'Description',
            controller: _description,
            minLines: 4,
            maxLines: 10,
            maxLength: 2000,
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.newline,
          ),
        ],
      ),
    ),
    const SizedBox(height: AppSpacing.lg),
    _ListField(label: 'What’s included', items: _inclusions, hint: 'e.g. Chai and snacks', onChanged: (l) => _set(() => _inclusions = l)),
    _ListField(label: 'Tags', items: _tags, hint: 'e.g. sunrise', onChanged: (l) => _set(() => _tags = l)),
  ];

  // ---------------------------------------------------------------- step 3

  List<Widget> _details() {
    const bring = <String>['Sneakers', 'Water', 'Cap', 'ID', 'Raincoat', 'Cash for snacks'];
    return <Widget>[
      const _Label('Photos', 'At least ${ListingDraft.minPhotos}. The first is your cover. Tap one to move or remove it.'),
      LayoutBuilder(
        builder: (context, c) {
          final per = c.maxWidth >= 560 ? 5 : 3;
          final size = (c.maxWidth - AppSpacing.sm * (per - 1)) / per;
          return Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: <Widget>[
              for (final (i, url) in _photos.indexed)
                Semantics(
                  button: true,
                  label: i == 0 ? 'Cover photo. Change' : 'Photo ${i + 1}. Change',
                  excludeSemantics: true,
                  child: Pressable(
                    onTap: () => _photoMenu(i),
                    builder: (_, _) => Stack(
                      children: <Widget>[
                        Container(
                          width: size,
                          height: size,
                          clipBehavior: Clip.antiAlias,
                          decoration: BoxDecoration(
                            borderRadius: AppRadii.groupR,
                            border: Border.all(color: i == 0 ? AppColors.ink : AppColors.line, width: AppSizes.outline),
                          ),
                          child: ExperienceImage(url: url, categoryId: _categoryId, alt: '', variant: i, cacheWidth: 400),
                        ),
                        if (i == 0)
                          const Positioned(
                            left: AppSpacing.sm,
                            bottom: AppSpacing.sm,
                            child: StatusPill(label: 'Cover', color: AppColors.surface),
                          ),
                      ],
                    ),
                  ),
                ),
              if (_photos.length < ListingDraft.maxPhotos)
                SizedBox(
                  width: size,
                  height: size,
                  child: DashedBox(
                    onTap: _addPhotos,
                    semanticLabel: 'Add photos',
                    child: const Center(child: AppIcon(Icons.add_rounded)),
                  ),
                ),
            ],
          );
        },
      ),
      const SizedBox(height: AppSpacing.md),
      const InfoNote('No stock photos, logos or other people’s pictures. Ask guests before you post photos of their faces.'),
      _gap,
      const _Label('What should guests bring?'),
      _wrap(<Widget>[
        for (final b in <String>{...bring, ..._bring}) AppChip(label: b, selected: _bring.contains(b), onTap: () => _set(() => _toggle(_bring, b))),
      ]),
      const SizedBox(height: AppSpacing.sm),
      _AddItem(label: 'something else to bring', hint: 'Something else, e.g. torch', onAdd: (v) => _set(() => _bring = <String>{..._bring, v}.toList())),
      _gap,
      AppTextField(
        label: 'Safety notes',
        controller: _safety,
        hint: 'e.g. Steps near the fort get slippery in the rain.',
        minLines: 2,
        maxLines: 5,
        maxLength: 500,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.newline,
      ),
      const SizedBox(height: AppSpacing.md),
      AppTextField(
        label: 'For women and solo guests',
        controller: _soloSafety,
        hint: 'e.g. We finish at the main road, and wait until everyone has a ride.',
        helper: 'Guests see this next to your checks. Only write what you do every time.',
        minLines: 2,
        maxLines: 5,
        maxLength: 300,
        textCapitalization: TextCapitalization.sentences,
        textInputAction: TextInputAction.newline,
      ),
    ];
  }

  // ---------------------------------------------------------------- step 4

  List<Widget> _rules() {
    final rate = ref.watch(feeRateProvider(_categoryId)).value;
    final price = _pricePaise;
    final fee = rate == null ? null : PricingEngine.commission(price, rate);
    final known = CancellationPolicy.of(_cancelHours, allowed: _canCancel);
    final rupees = price ~/ Money.paisePerRupee;
    void move(int by) => _price.text = '${(rupees + by).clamp(_minPrice() ~/ Money.paisePerRupee, 99999)}';
    return <Widget>[
      AppCard(
        pop: true,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            const Text('Price per guest', style: AppText.title),
            const SizedBox(height: AppSpacing.sm),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AppIconButton(icon: Icons.remove_rounded, label: 'Lower the price', outlined: true, onPressed: () => move(-50)),
                const SizedBox(width: AppSpacing.md),
                const ExcludeSemantics(child: Text('₹', style: AppText.stat)),
                Flexible(
                  child: IntrinsicWidth(
                    child: Semantics(
                      label: 'Price per guest in rupees',
                      child: TextField(
                        controller: _price,
                        style: AppText.stat,
                        keyboardType: TextInputType.number,
                        inputFormatters: <TextInputFormatter>[FilteringTextInputFormatter.digitsOnly, LengthLimitingTextInputFormatter(5)],
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          filled: false,
                          contentPadding: EdgeInsets.symmetric(vertical: AppSpacing.sm),
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                AppIconButton(icon: Icons.add_rounded, label: 'Raise the price', outlined: true, onPressed: () => move(50)),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            KeyValueRow(label: 'Guest pays', value: Money.format(price)),
            if (fee != null) ...<Widget>[
              KeyValueRow(label: 'Elsewhrr fee · ${Money.formatBps(rate!)}', value: '−${Money.format(fee)}'),
              KeyValueRow(label: 'GST on the fee · ${Money.formatBps(PricingEngine.gstOnFeeBps)}', value: '−${Money.format(PricingEngine.gstOnFee(fee))}'),
              const Divider(color: AppColors.divider),
              KeyValueRow(label: 'You get per guest', value: Money.format(PricingEngine.hostShare(price, fee)), emphasis: true, valueColor: AppColors.green),
            ],
            const SizedBox(height: AppSpacing.xs),
            const Text('Before GST TCS and income-tax TDS, which apply only where the law requires.', style: AppText.caption),
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.ghost(label: 'How fees work', size: AppButtonSize.small, onPressed: () => context.push(Routes.hostCommission)),
            ),
          ],
        ),
      ),
      _gap,
      const _Label('Cancellation rule', 'Shown to guests before they pay'),
      if (known == null)
        _Policy(name: 'Your current rule', summary: CancellationPolicy.sentence(_cancelHours, canCancel: true, canMove: true), selected: true, onTap: () {}),
      for (final p in CancellationPolicy.values)
        _Policy(
          name: p.label,
          summary: p.summary,
          selected: p == known,
          onTap: () => _set(() {
            _canCancel = p.hours != null;
            _cancelHours = p.hours ?? CancellationPolicy.flexible.hours!;
          }),
        ),
      const SizedBox(height: AppSpacing.sm),
      AppCard(
        padding: EdgeInsets.zero,
        child: ToggleRow(
          title: 'Guests can change their date',
          subtitle: _canMove ? 'Until ${CancellationPolicy.window(_cancelHours)} before, if another date has seats.' : 'They can’t move to another date.',
          value: _canMove,
          onChanged: (v) => _set(() => _canMove = v),
        ),
      ),
      const SizedBox(height: AppSpacing.md),
      const InfoNote('If you cancel, every guest gets a full refund whatever rule you pick. New rules only apply to new bookings.'),
    ];
  }
}

class _Policy extends StatelessWidget {
  const _Policy({required this.name, required this.summary, required this.selected, required this.onTap});

  final String name;
  final String summary;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: AppCard(
        onTap: onTap,
        shadow: false,
        color: selected ? AppColors.sunLight : AppColors.surface,
        border: Border.all(color: selected ? AppColors.ink : AppColors.line, width: AppSizes.outline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(name, style: AppText.title),
            Text(summary, style: AppText.caption),
          ],
        ),
      ),
    ),
  );
}

class _Result extends StatelessWidget {
  const _Result({required this.res, required this.hasLiveVersion});

  final SubmitResult res;
  final bool hasLiveVersion;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, 0, AppSpacing.xxl, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppIcon(res.liveNow ? Icons.check_circle_rounded : Icons.hourglass_top_rounded, size: 48, color: res.liveNow ? AppColors.green : AppColors.royal),
          const SizedBox(height: AppSpacing.md),
          Text(res.etaLabel, style: AppText.title, textAlign: TextAlign.center),
          const SizedBox(height: AppSpacing.sm),
          Text(
            res.liveNow
                ? 'Our team may still look at them later.'
                : hasLiveVersion
                ? 'Guests keep seeing and booking the current version until then.'
                : 'We’ll tell you as soon as it’s approved. Then you can add dates.',
            style: AppText.bodyMuted,
            textAlign: TextAlign.center,
          ),
          if (res.flags.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            const Text('Our checker noticed', style: AppText.title),
            for (final f in res.flags)
              Padding(
                padding: const EdgeInsets.only(top: AppSpacing.xs),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    AppIcon(
                      f['severity'] == 'warn' ? Icons.warning_amber_rounded : Icons.info_outline_rounded,
                      size: 18,
                      color: f['severity'] == 'warn' ? AppColors.danger : AppColors.royal,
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
          AppButton(label: 'Continue', onPressed: () => Navigator.of(context).pop()),
        ],
      ),
    );
  }
}

class _MeetingSheet extends ConsumerStatefulWidget {
  const _MeetingSheet({required this.name, required this.hoodId, required this.hoods, required this.spot, required this.city, required this.spotNeeded});

  final String name;
  final String? hoodId;
  final List<Neighbourhood> hoods;
  final Spot? spot;
  final City city;

  /// Listings already live can be saved without one.
  final bool spotNeeded;

  @override
  ConsumerState<_MeetingSheet> createState() => _MeetingSheetState();
}

class _MeetingSheetState extends ConsumerState<_MeetingSheet> {
  late final _c = TextEditingController(text: widget.name);
  final _paste = TextEditingController();
  late String? _hoodId = widget.hoodId;
  late Spot? _spot = widget.spot;
  String? _problem;
  bool _finding = false;

  @override
  void dispose() {
    _c.dispose();
    _paste.dispose();
    super.dispose();
  }

  City get _city => widget.city;

  Future<void> _here() async {
    setState(() {
      _finding = true;
      _problem = null;
    });
    // The place only matters to the demo, which "is" wherever it's told.
    final (at, problem) = await ref.read(checkInDeviceProvider).locate(QuestPlace(lat: _city.lat, lng: _city.lng));
    if (!mounted) return;
    setState(() {
      _finding = false;
      if (at == null) {
        _problem = problem == LocateProblem.denied
            ? 'Elsewhrr can’t see your location. Allow it in Settings, or paste the spot.'
            : 'Couldn’t find you. Try again outside.';
      } else if (at.accuracyM > MeetingSpot.maxAccuracyM) {
        _problem = 'Your phone is only sure to about ${at.accuracyM.round()} m. Step outside and try again.';
      } else {
        final s = (lat: at.lat, lng: at.lng);
        _problem = MeetingSpot.check(s, cityLat: _city.lat, cityLng: _city.lng, cityName: _city.name);
        if (_problem == null) _spot = s;
      }
    });
  }

  (Spot?, String?) _read(String text) => MeetingSpot.parse(text, cityLat: _city.lat, cityLng: _city.lng, cityName: _city.name);

  Future<void> _pasted() async {
    if (_finding) return;
    final text = _paste.text;
    var (s, problem) = _read(text);
    if (s == null && MapsLink.shortIn(text) != null) {
      setState(() {
        _finding = true;
        _problem = null;
      });
      final links = await ref.read(openShortLinkProvider)(text);
      if (!mounted) return;
      problem = 'This link doesn’t say where the pin is. Copy the two numbers instead.';
      for (final link in links) {
        final (found, why) = _read(link);
        if (found != null) s = found;
        if (why != null && found == null && links.last == link) problem = why;
      }
    }
    setState(() {
      _finding = false;
      _problem = s == null ? problem : null;
      if (s != null) {
        _spot = s;
        _paste.clear();
      }
    });
  }

  Future<void> _maps(String query) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri.https('www.google.com', '/maps/search/', <String, String>{'api': '1', 'query': query}), mode: LaunchMode.externalApplication);
    } on Object {
      ok = false;
    }
    if (!ok && mounted) setState(() => _problem = 'Couldn’t open Google Maps on this device.');
  }

  List<Widget> _setSpot(Spot s) {
    final near = TravelTime.nearest(_city.slug, s.lat, s.lng);
    final km = DiscoveryRanking.kmBetween(_city.lat, _city.lng, s.lat, s.lng);
    return <Widget>[
      Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: AppRadii.cardR,
          border: Border.all(width: AppSizes.outline),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            if (near != null) MeetingMap(lat: s.lat, lng: s.lng, station: near.$1, stationKm: near.$2),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Text(
                near == null ? 'About ${km.toStringAsFixed(1)} km from the middle of ${_city.name}' : MeetingMap.caption(near.$1, s.lat, s.lng, near.$2),
                style: AppText.small,
              ),
            ),
          ],
        ),
      ),
      if (widget.spot == s && _c.text.trim() != widget.name) ...<Widget>[
        const SizedBox(height: AppSpacing.sm),
        const Text('You changed the meeting point. Is this still the right spot?', style: AppText.small),
      ],
      const SizedBox(height: AppSpacing.sm),
      Wrap(
        spacing: AppSpacing.sm,
        runSpacing: AppSpacing.sm,
        children: <Widget>[
          AppButton.secondary(label: 'Check on Google Maps', size: AppButtonSize.small, expand: false, onPressed: () => _maps('${s.lat},${s.lng}')),
          AppButton.ghost(label: 'Set it again', size: AppButtonSize.small, expand: false, onPressed: () => setState(() => _spot = null)),
        ],
      ),
    ];
  }

  List<Widget> _findSpot() => <Widget>[
    AppButton.secondary(
      label: 'I’m there now',
      icon: Icons.my_location_rounded,
      size: AppButtonSize.small,
      loading: _finding,
      onPressed: _finding ? null : _here,
    ),
    const SizedBox(height: AppSpacing.sm),
    AppButton.secondary(
      label: 'Find it on Google Maps',
      icon: Icons.map_outlined,
      size: AppButtonSize.small,
      onPressed: () => _maps(_c.text.trim().isEmpty ? _city.name : '${_c.text.trim()}, ${_city.name}'),
    ),
    const SizedBox(height: AppSpacing.md),
    const Text('In Google Maps, tap Share on the place and copy the link. Or press and hold the spot and copy the two numbers.', style: AppText.small),
    const SizedBox(height: AppSpacing.sm),
    AppTextField(
      label: 'Paste the link or numbers',
      controller: _paste,
      hint: 'maps.app.goo.gl/… or 19.02371, 72.81654',
      textInputAction: TextInputAction.done,
      onChanged: (_) => setState(() => _problem = null),
      onSubmitted: (_) => _pasted(),
    ),
    const SizedBox(height: AppSpacing.sm),
    AppButton.secondary(label: 'Use this spot', size: AppButtonSize.small, loading: _finding && _paste.text.trim().isNotEmpty, onPressed: _finding || _paste.text.trim().isEmpty ? null : _pasted),
  ];

  @override
  Widget build(BuildContext context) {
    final ready = _c.text.trim().length >= 5 && (_spot != null || !widget.spotNeeded);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xxl, AppSpacing.sm, AppSpacing.xxl, AppSpacing.xl),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          AppTextField(
            label: 'Meeting point',
            controller: _c,
            hint: 'e.g. Koliwada main gate, near Worli Fort',
            textCapitalization: TextCapitalization.sentences,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: AppSpacing.lg),
          const _Label('Exact spot', 'For directions and the nearest station'),
          if (_spot case final s?) ..._setSpot(s) else ..._findSpot(),
          if (_problem != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            Semantics(
              liveRegion: true,
              child: Text(_problem!, style: AppText.small.copyWith(color: AppColors.danger)),
            ),
          ],
          if (widget.hoods.isNotEmpty) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            const _Label('Neighbourhood'),
            Wrap(
              spacing: AppSpacing.sm,
              runSpacing: AppSpacing.sm,
              children: <Widget>[
                for (final h in widget.hoods)
                  AppChip(label: h.name, selected: h.id == _hoodId, onTap: () => setState(() => _hoodId = _hoodId == h.id ? null : h.id)),
              ],
            ),
          ],
          const SizedBox(height: AppSpacing.xl),
          AppButton(label: 'Save', onPressed: ready ? () => Navigator.of(context).pop((_c.text.trim(), _hoodId, _spot ?? widget.spot)) : null),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text, [this.hint]);

  final String text;
  final String? hint;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: AppSpacing.sm),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(text, style: AppText.title),
        if (hint != null) Text(hint!, style: AppText.caption),
      ],
    ),
  );
}

class _Stepper extends StatelessWidget {
  const _Stepper({required this.label, required this.value, required this.min, required this.max, required this.onChanged});

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(child: Text(label, style: AppText.title)),
      AppIconButton(icon: Icons.remove_rounded, label: 'Fewer guests', outlined: true, onPressed: value <= min ? null : () => onChanged(value - 1)),
      SizedBox(
        width: MediaQuery.textScalerOf(context).scale(44),
        child: Text('$value', style: AppText.h3, textAlign: TextAlign.center),
      ),
      AppIconButton(icon: Icons.add_rounded, label: 'More guests', outlined: true, onPressed: value >= max ? null : () => onChanged(value + 1)),
    ],
  );
}

class _AddItem extends StatefulWidget {
  const _AddItem({required this.label, required this.hint, required this.onAdd});

  final String label;
  final String hint;
  final ValueChanged<String> onAdd;

  @override
  State<_AddItem> createState() => _AddItemState();
}

class _AddItemState extends State<_AddItem> {
  final _c = TextEditingController();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add() {
    final t = _c.text.trim();
    if (t.isEmpty) return;
    widget.onAdd(t);
    _c.clear();
  }

  @override
  Widget build(BuildContext context) => Row(
    children: <Widget>[
      Expanded(
        child: AppTextField(label: '', controller: _c, hint: widget.hint, textInputAction: TextInputAction.done, onSubmitted: (_) => _add()),
      ),
      const SizedBox(width: AppSpacing.sm),
      AppIconButton(icon: Icons.add_rounded, label: 'Add ${widget.label}', filled: true, onPressed: _add),
    ],
  );
}

/// Editable list of short strings shown as removable chips.
class _ListField extends StatelessWidget {
  const _ListField({required this.label, required this.items, required this.hint, required this.onChanged});

  final String label;
  final List<String> items;
  final String hint;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          _Label(label),
          if (items.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: Wrap(
                spacing: AppSpacing.sm,
                runSpacing: AppSpacing.sm,
                children: <Widget>[
                  for (final i in items)
                    InputChip(
                      label: Text(i, style: AppText.chip.copyWith(color: AppColors.ink)),
                      onDeleted: () => onChanged(<String>[...items]..remove(i)),
                      deleteButtonTooltipMessage: 'Remove $i',
                      backgroundColor: AppColors.surface,
                      side: const BorderSide(color: AppColors.line),
                      shape: const StadiumBorder(),
                    ),
                ],
              ),
            ),
          _AddItem(label: 'to ${label.toLowerCase()}', hint: hint, onAdd: (v) => onChanged(<String>{...items, v}.toList())),
        ],
      ),
    );
  }
}
