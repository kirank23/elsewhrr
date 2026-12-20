import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../app/routes.dart';
import '../../../app/sign_in.dart';
import '../../../core/clock.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../core/result.dart';
import '../../../data/providers.dart' hide CheckInResult;
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../data/device_check_in.dart';
import '../domain/area_quest.dart';
import '../domain/check_in.dart';
import '../passport_providers.dart';
import 'quest_actions.dart' show SheetBody;

Future<void> startCheckIn(BuildContext context, WidgetRef ref, AreaQuest quest) async {
  if (!await requireSignIn(context, ref, SignInReason.account) || !context.mounted) return;
  await BottomSheetX.show<void>(
    context,
    title: 'Check in',
    overNav: true,
    builder: (_) => SheetBody(child: CheckInFlow(quest: quest)),
  );
}

/// "1.2 km", or "240 m" when close.
String awayText(double metres) => metres < 1000 ? '${(metres / 10).ceil() * 10} m' : '${(metres / 1000).toStringAsFixed(1)} km';

enum _Step { explain, locating, denied, noSignal, lowAccuracy, tooFar, mocked, camera, preview, sending, saved, failed }

/// Explains, finds the phone once, takes one photo, and sends both. The
/// position lives only in this widget.
class CheckInFlow extends ConsumerStatefulWidget {
  const CheckInFlow({super.key, required this.quest});

  final AreaQuest quest;

  @override
  ConsumerState<CheckInFlow> createState() => _CheckInFlowState();
}

class _CheckInFlowState extends ConsumerState<CheckInFlow> {
  _Step _step = _Step.explain;
  SpotReading? _at;
  double _distance = 0;
  Uint8List? _photo;
  bool _public = false;
  bool _consent = false;
  String _error = '';

  CheckInDevice get _device => ref.read(checkInDeviceProvider);

  void _go(_Step s) {
    if (mounted) setState(() => _step = s);
  }

  CheckInRequest _request(SpotReading at, {String? photo}) => CheckInRequest(
    questId: widget.quest.id,
    lat: at.lat,
    lng: at.lng,
    accuracyM: at.accuracyM,
    isMocked: at.isMocked,
    photoPath: photo,
    photoPublic: _public && _consent,
    peopleConsent: _public && _consent,
  );

  Future<void> _locate() async {
    _go(_Step.locating);
    final (at, problem) = await _device.locate(widget.quest.place!);
    if (!mounted) return;
    if (at == null) return _go(problem == LocateProblem.denied ? _Step.denied : _Step.noSignal);
    _judge(at, CheckInRules.evaluate(widget.quest, _request(at), ref.read(clockProvider).now().ist));
  }

  void _judge(SpotReading at, CheckInResult r) {
    _distance = r.distanceM ?? 0;
    switch (r.outcome) {
      case CheckInOutcome.ok:
        _at = at;
        _go(_Step.camera);
        unawaited(_takePhoto());
      case CheckInOutcome.tooFar:
        _go(_Step.tooFar);
      case CheckInOutcome.lowAccuracy:
        _go(_Step.lowAccuracy);
      case CheckInOutcome.mocked:
        _go(_Step.mocked);
      case CheckInOutcome.outOfSeason:
        _fail('This quest isn’t in season right now.');
      case CheckInOutcome.alreadyDone:
        _fail('You’ve already done this one.');
    }
  }

  void _fail(String message) {
    _error = message;
    _go(_Step.failed);
  }

  Future<void> _takePhoto() async {
    Uint8List? p;
    try {
      p = await _device.takePhoto();
    } on PlatformException {
      if (mounted) Toast.show(context, 'Allow the camera in Settings to take the photo.', kind: ToastKind.error);
    }
    if (!mounted) return;
    if (p != null) _photo = p;
    _go(_photo == null ? _Step.camera : _Step.preview);
  }

  Future<void> _send() async {
    _go(_Step.sending);
    final nav = Navigator.of(context);
    CheckInRequest? request;
    try {
      final photo = await _device.savePhoto(widget.quest.id, _photo!);
      request = _request(_at!, photo: photo);
      final r = await ref.read(passportRepositoryProvider).checkIn(request);
      if (!mounted) return;
      if (!r.ok) return _judge(_at!, r);
      ref.read(checkInNewsProvider.notifier).tell(widget.quest, r);
      nav.pop();
    } on AppFailure catch (f) {
      if (!mounted) return;
      if (request != null && (f.isOffline || f.kind == FailureKind.network)) {
        ref.read(checkInQueueProvider.notifier).add(widget.quest, request);
        return _go(_Step.saved);
      }
      _fail(f.message);
    } on Exception {
      _fail('We couldn’t save your photo. Please try again.');
    }
  }

  Future<void> _directions() async {
    final p = widget.quest.place!;
    var ok = false;
    try {
      ok = await launchUrl(Uri.parse('https://www.google.com/maps/dir/?api=1&destination=${p.lat},${p.lng}'), mode: LaunchMode.externalApplication);
    } on Object {
      ok = false;
    }
    if (!ok && mounted) Toast.show(context, 'Couldn’t open Maps on this device.', kind: ToastKind.error);
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      container: true,
      child: switch (_step) {
        _Step.explain => _Message(
          icon: Icons.place_rounded,
          title: widget.quest.title,
          text: 'We’ll check you’re at the spot and ask for one photo. We don’t keep your location.',
          actions: <Widget>[AppButton(label: 'Continue', onPressed: _locate)],
        ),
        _Step.locating => const _Busy('Finding you…'),
        _Step.denied => _Message(
          icon: Icons.location_off_rounded,
          title: 'Location is off',
          text: 'Turn on location for Elsewhrr in your phone’s settings, then come back and check in. We only use it at this moment.',
          actions: <Widget>[
            AppButton(
              label: 'Open settings',
              onPressed: () {
                unawaited(_device.openSettings());
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
        _Step.noSignal || _Step.lowAccuracy => _Message(
          icon: Icons.gps_not_fixed_rounded,
          title: 'Not quite there yet',
          text: 'Your location isn’t precise yet. Step outside or wait a moment.',
          actions: <Widget>[AppButton(label: 'Try again', onPressed: _locate)],
        ),
        _Step.tooFar => _Message(
          icon: Icons.directions_walk_rounded,
          title: 'A little further to go',
          text: 'You’re about ${awayText(_distance)} away. Check in when you get there.',
          actions: <Widget>[
            AppButton(label: 'Directions', icon: Icons.directions_rounded, onPressed: _directions),
            AppButton.secondary(label: 'Try again', onPressed: _locate),
          ],
        ),
        _Step.mocked => const _Message(
          icon: Icons.gps_off_rounded,
          title: 'We couldn’t confirm your location.',
          text: 'Please try again later from the spot itself.',
          actions: <Widget>[],
        ),
        _Step.camera => _Message(
          icon: Icons.photo_camera_rounded,
          title: 'You’re here!',
          text: 'Take one photo of the spot to finish.',
          actions: <Widget>[AppButton(label: 'Take photo', icon: Icons.photo_camera_rounded, onPressed: _takePhoto)],
        ),
        _Step.preview => _preview(),
        _Step.sending => const _Busy('Checking you in…'),
        _Step.saved => _Message(
          icon: Icons.cloud_off_rounded,
          title: 'Saved',
          text: 'Saved. We’ll check you in when you’re back online. Keep the app open until then.',
          actions: <Widget>[AppButton(label: 'OK', onPressed: () => Navigator.of(context).pop())],
        ),
        _Step.failed => _Message(
          icon: Icons.error_outline_rounded,
          title: 'That didn’t work',
          text: _error,
          actions: <Widget>[
            if (_photo != null && _at != null) AppButton(label: 'Try again', onPressed: _send),
            AppButton.secondary(label: 'Close', onPressed: () => Navigator.of(context).pop()),
          ],
        ),
      },
    );
  }

  Widget _preview() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      ClipRRect(
        borderRadius: AppRadii.groupR,
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: Image.memory(_photo!, fit: BoxFit.cover, semanticLabel: 'Your photo'),
        ),
      ),
      const SizedBox(height: AppSpacing.sm),
      ToggleRow(
        title: 'Show this photo on my public profile',
        value: _public,
        onChanged: (v) => setState(() {
          _public = v;
          _consent = false;
        }),
      ),
      if (_public) ...<Widget>[
        CheckboxListTile(
          value: _consent,
          onChanged: (v) => setState(() => _consent = v ?? false),
          controlAffinity: ListTileControlAffinity.leading,
          title: const Text('Everyone who can be recognised in this photo agreed to it being shown.', style: AppText.small),
        ),
        if (!_consent) const Text('Until you tick this, the photo stays private.', style: AppText.caption),
      ],
      const SizedBox(height: AppSpacing.md),
      AppButton(label: 'Use photo', onPressed: _send),
      const SizedBox(height: AppSpacing.sm),
      AppButton.secondary(label: 'Retake', onPressed: _takePhoto),
    ],
  );
}

class _Busy extends StatelessWidget {
  const _Busy(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        const CircularProgressIndicator(color: AppColors.ink),
        const SizedBox(height: AppSpacing.lg),
        Text(text, style: AppText.bodyStrong),
      ],
    ),
  );
}

class _Message extends StatelessWidget {
  const _Message({required this.icon, required this.title, required this.text, required this.actions});

  final IconData icon;
  final String title;
  final String text;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    mainAxisSize: MainAxisSize.min,
    children: <Widget>[
      Align(alignment: Alignment.centerLeft, child: IconTile(icon, size: 56)),
      const SizedBox(height: AppSpacing.md),
      Text(title, style: AppText.h3),
      const SizedBox(height: AppSpacing.xs),
      Text(text, style: AppText.body),
      const SizedBox(height: AppSpacing.lg),
      for (final (i, a) in actions.indexed) ...<Widget>[if (i > 0) const SizedBox(height: AppSpacing.sm), a],
    ],
  );
}
