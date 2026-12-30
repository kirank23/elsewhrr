import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../core/clock.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../core/responsive.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import '../common/account_providers.dart';
import '../common/customer_providers.dart';
import 'call.dart';
import 'sos_sharing.dart';

/// Emergency help: 112 first, then an alert to the people you trust. Calling
/// 112 never waits for data to load.
class SosScreen extends ConsumerStatefulWidget {
  const SosScreen({super.key, required this.code});

  final String code;

  @override
  ConsumerState<SosScreen> createState() => _SosScreenState();
}

class _SosScreenState extends ConsumerState<SosScreen> {
  final Set<String> _off = <String>{};
  bool _team = true;
  bool _busy = false;
  String? _error;

  Future<void> _call112() => dial(context, '112', fallback: 'Couldn’t open the dialler. Dial 112 yourself.');

  Future<void> _send(Booking? booking, List<EmergencyContact> contacts) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    // Help matters more than a perfect position, so don't wait long for it.
    final position = await ref
        .read(locationRepositoryProvider)
        .current()
        .then<DevicePosition?>((r) => r.valueOrNull)
        .timeout(const Duration(seconds: 5), onTimeout: () => null);
    final r = await ref
        .read(safetyRepositoryProvider)
        .raiseSos(
          bookingId: booking?.id,
          position: position,
          contactIds: <String>{
            for (final c in contacts)
              if (!_off.contains(c.id)) c.id,
          },
          notifyTeam: _team,
        );
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = r.failureOrNull?.message;
    });
  }

  Future<void> _safe(String alertId) async {
    setState(() => _busy = true);
    final r = await ref.read(safetyRepositoryProvider).markSosSafe(alertId);
    if (!mounted) return;
    setState(() => _busy = false);
    r.fold(
      (_) => Toast.show(context, 'Glad you’re safe. We’ve stopped sharing your location.', kind: ToastKind.success),
      (f) => Toast.show(context, f.message, kind: ToastKind.error),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = ref.watch(bookingProvider(widget.code)).value;
    final contacts = ref.watch(emergencyContactsProvider).value ?? const <EmergencyContact>[];
    final now = ref.watch(nowProvider).value ?? ref.read(clockProvider).now();
    final open = ref.watch(openSosProvider).value;
    final alert = open != null && open.shareUntil.isAfter(now) ? open : null;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: AppScaffold(
        gradient: false,
        safeTop: false,
        body: ListView(
          padding: const EdgeInsets.only(bottom: AppSpacing.huge),
          children: <Widget>[
            _header(),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.lg, AppSpacing.page, 0),
              child: ContentWidth(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    if (alert == null) _alertCard(vm?.booking, contacts) else _sharingCard(alert, contacts),
                    const SizedBox(height: AppSpacing.md),
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          if (vm != null) ...<Widget>[
                            Expanded(
                              child: AppResponsive.tight(
                                child: _Tile(
                                  icon: Icons.call_outlined,
                                  title: 'Call ${vm.host.shortName}',
                                  subtitle: 'Masked number · your host',
                                  onTap: () => callHost(context, vm.host),
                                ),
                              ),
                            ),
                            const SizedBox(width: AppSpacing.md),
                          ],
                          Expanded(
                            child: AppResponsive.tight(
                              child: _Tile(
                                icon: Icons.person_outline_rounded,
                                title: contacts.isEmpty ? 'Add contacts' : 'Edit contacts',
                                subtitle: contacts.isEmpty ? 'None saved yet' : '${contacts.length} saved',
                                onTap: () => context.push(Routes.emergencyContacts),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      'Elsewhrr’s team can’t send police or an ambulance. For that, always call 112.',
                      style: AppText.caption,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _header() => ColoredBox(
    color: AppColors.danger,
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, AppSpacing.xl),
        child: ContentWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  AppIconButton(
                    icon: Icons.close_rounded,
                    label: 'Close',
                    filled: true,
                    onPressed: () => context.canPop() ? context.pop() : context.go(Routes.tripDay(widget.code)),
                  ),
                  const Spacer(),
                  Text('SAFETY', style: AppText.overline.copyWith(color: AppColors.onInk)),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Semantics(
                header: true,
                child: Text('Need help right now?', style: AppText.h1.copyWith(color: AppColors.onInk)),
              ),
              const SizedBox(height: AppSpacing.sm),
              Text('If anyone is in danger, call the emergency number first.', style: AppText.body.copyWith(color: AppColors.onInk)),
              const SizedBox(height: AppSpacing.lg),
              Semantics(
                button: true,
                label: 'Call 112',
                excludeSemantics: true,
                onTap: _call112,
                child: Pressable(
                  onTap: _call112,
                  pop: true,
                  builder: (context, pressed) => Container(
                    constraints: const BoxConstraints(minHeight: 64),
                    margin: const EdgeInsets.only(bottom: 4),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppRadii.pillR,
                      border: Border.all(width: AppSizes.outline),
                      boxShadow: AppShadows.hard(pressed ? 2 : 4),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: <Widget>[
                        const AppIcon(Icons.call_rounded, color: AppColors.danger),
                        const SizedBox(width: AppSpacing.md),
                        Text('Call 112', style: AppText.h3.copyWith(color: AppColors.danger)),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _alertCard(Booking? booking, List<EmergencyContact> contacts) {
    final someone = _team || contacts.any((c) => !_off.contains(c.id));
    return AppCard(
      pop: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(header: true, child: const Text('Alert my people', style: AppText.h3)),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'Sends an SMS with your live location and trip details. Location stays shared for 2 hours or until you say you’re safe.',
            style: AppText.smallMuted,
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final c in contacts)
            _Check(
              title: c.name,
              subtitle: 'Emergency contact',
              value: !_off.contains(c.id),
              onChanged: (v) => setState(() => v ? _off.remove(c.id) : _off.add(c.id)),
            ),
          _Check(title: 'Elsewhrr safety team', subtitle: 'On call 24 hours · calls you back', value: _team, onChanged: (v) => setState(() => _team = v)),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm),
                child: Text(
                  'The alert wasn’t sent. ${_error!}',
                  style: AppText.small.copyWith(color: AppColors.danger, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          AppButton(
            label: 'Send alert with my location',
            variant: AppButtonVariant.sun,
            loading: _busy,
            onPressed: _busy || !someone ? null : () => _send(booking, contacts),
          ),
        ],
      ),
    );
  }

  Widget _sharingCard(SosAlert a, List<EmergencyContact> contacts) {
    final told = <String>[
      for (final c in contacts)
        if (a.contactIds.contains(c.id)) c.name,
      if (a.notifyTeam) 'the Elsewhrr safety team',
    ];
    return AppCard(
      pop: true,
      color: AppColors.greenLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Semantics(liveRegion: true, header: true, child: const Text('Alert sent', style: AppText.h3)),
          const SizedBox(height: AppSpacing.xs),
          Text(
            'We told ${told.length < 2 ? told.join() : '${told.take(told.length - 1).join(', ')} and ${told.last}'} at ${a.createdAt.time}.',
            style: AppText.body,
          ),
          const SizedBox(height: AppSpacing.md),
          KeyValueRow(label: 'Location shared until', value: a.shareUntil.time),
          KeyValueRow(label: 'Last updated', value: a.lat == null ? 'Looking for you…' : a.updatedAt.time),
          const SizedBox(height: AppSpacing.md),
          AppButton(label: 'I’m safe', icon: Icons.check_rounded, loading: _busy, onPressed: _busy ? null : () => _safe(a.id)),
          if (a.ticketId != null) ...<Widget>[
            const SizedBox(height: AppSpacing.sm),
            AppButton.secondary(label: 'Message the safety team', onPressed: () => context.push(Routes.supportChat(a.ticketId!))),
          ],
        ],
      ),
    );
  }
}

class _Check extends StatelessWidget {
  const _Check({required this.title, required this.subtitle, required this.value, required this.onChanged});

  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Material(
    type: MaterialType.transparency,
    child: CheckboxListTile(
      value: value,
      contentPadding: EdgeInsets.zero,
      controlAffinity: ListTileControlAffinity.leading,
      title: Text(title, style: AppText.bodyStrong),
      subtitle: Text(subtitle, style: AppText.caption),
      onChanged: (v) => onChanged(v ?? false),
    ),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => AppCard(
    onTap: onTap,
    semanticLabel: '$title. $subtitle',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        AppIcon(icon, size: AppSizes.iconLg),
        const SizedBox(height: AppSpacing.sm),
        Text(title, style: AppText.bodyStrong),
        Text(subtitle, style: AppText.caption),
      ],
    ),
  );
}
