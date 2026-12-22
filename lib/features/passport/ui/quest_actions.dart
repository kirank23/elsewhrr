import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:share_plus/share_plus.dart';

import '../../../app/routes.dart';
import '../../../app/sign_in.dart';
import '../../../core/clock.dart';
import '../../../core/extensions/datetime_x.dart';
import '../../../core/result.dart';
import '../../../data/providers.dart';
import '../../../theme/theme.dart';
import '../../../widgets/widgets.dart';
import '../domain/area_quest.dart';
import '../passport_providers.dart';
import 'city_map_view.dart' show questColor;

/// What goes inside a bottom sheet: room at the sides, space under the last
/// button, and scrolling when large text makes it taller than the screen.
class SheetBody extends StatelessWidget {
  const SheetBody({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => SingleChildScrollView(
    padding: const EdgeInsets.fromLTRB(
      AppSpacing.xxl,
      AppSpacing.lg,
      AppSpacing.xxl,
      AppSpacing.xxxl,
    ),
    child: child,
  );
}

class QuestKindTag extends StatelessWidget {
  const QuestKindTag(this.kind, {super.key});

  final QuestKind kind;

  @override
  Widget build(BuildContext context) => StatusPill(
    label: kind.label,
    color: questColor(kind),
    textColor: AppColors.ink,
  );
}

/// "July", "June to August", or "June, October".
String seasonMonths(QuestSeason s) {
  String name(int m) =>
      DateFormat('MMMM', 'en_US').format(DateTime.utc(2026, m));
  final m = s.months;
  if (m.length == 1) return name(m.first);
  var inARow = true;
  for (int i = 1; i < m.length; i++) {
    if (m[i] != m[i - 1] % 12 + 1) inARow = false;
  }
  return inARow
      ? '${name(m.first)} to ${name(m.last)}'
      : m.map(name).join(', ');
}

Future<void> _save(
  BuildContext context,
  WidgetRef ref,
  Future<void> Function() call,
  String done,
) async {
  if (!await requireSignIn(context, ref, SignInReason.account)) return;
  try {
    await call();
    if (context.mounted) Toast.show(context, done, kind: ToastKind.success);
  } on AppFailure catch (f) {
    if (context.mounted) Toast.show(context, f.message, kind: ToastKind.error);
  }
}

/// "Notify me" for an area that isn't open yet.
class NotifyAreaButton extends ConsumerWidget {
  const NotifyAreaButton({
    super.key,
    required this.areaId,
    required this.areaName,
  });

  final String areaId;
  final String areaName;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final on =
        ref.watch(passportRemindersProvider).value?.contains(areaId) ?? false;
    return AppButton(
      size: AppButtonSize.small,
      label: on ? 'We’ll tell you' : 'Notify me',
      icon: on ? Icons.check_rounded : Icons.notifications_none_rounded,
      onPressed: on
          ? null
          : () => _save(
              context,
              ref,
              () =>
                  ref.read(passportRepositoryProvider).remindAboutArea(areaId),
              'We’ll tell you when $areaName opens.',
            ),
    );
  }
}

/// The one button a quest needs now, with a line of help where it isn't obvious.
class QuestAction extends ConsumerWidget {
  const QuestAction({super.key, required this.quest});

  final AreaQuest quest;

  Future<void> _invite(BuildContext context, WidgetRef ref) async {
    if (!await requireSignIn(context, ref, SignInReason.account)) return;
    try {
      final v = await ref.read(socialRepositoryProvider).watchInvite().first;
      if (v == null) return;
      await SharePlus.instance.share(
        ShareParams(text: v.shareText, subject: 'Join me on Elsewhrr'),
      );
    } on Object {
      if (context.mounted)
        Toast.show(
          context,
          'Couldn’t open sharing on this device.',
          kind: ToastKind.error,
        );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final q = quest;
    final (String? help, Widget button) = _parts(context, ref, q);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (help != null) ...<Widget>[
          Text(help, style: AppText.smallMuted),
          const SizedBox(height: AppSpacing.sm),
        ],
        button,
      ],
    );
  }

  (String?, Widget) _parts(BuildContext context, WidgetRef ref, AreaQuest q) {
    if (q.done) {
      final photo = q.photoPath;
      return (
        null,
        Align(
          alignment: Alignment.centerLeft,
          child: AppButton.secondary(
            size: AppButtonSize.small,
            expand: false,
            label: photo == null ? 'Done' : 'Done · see photo',
            icon: Icons.check_rounded,
            onPressed: photo == null ? null : () => showQuestPhoto(context, q),
          ),
        ),
      );
    }
    if (ref.watch(checkInQueueProvider).any((x) => x.$1.id == q.id)) {
      return (
        'We’ll check you in when you’re back online. Keep the app open.',
        const AppButton.secondary(
          label: 'Saved',
          size: AppButtonSize.small,
          icon: Icons.cloud_off_rounded,
          onPressed: null,
        ),
      );
    }
    if (q.kind == QuestKind.social) {
      return (
        'Go to any experience here with 3 or more friends on one booking. It counts for each of you.',
        AppButton(
          label: 'Invite friends',
          size: AppButtonSize.small,
          icon: Icons.ios_share_rounded,
          onPressed: () => _invite(context, ref),
        ),
      );
    }
    if (!q.inSeason(ref.watch(clockProvider).now().ist)) {
      final from = seasonMonths(QuestSeason(<int>[q.season!.months.first]));
      return _remind(
        context,
        ref,
        q,
        'Open ${seasonMonths(q.season!)}.',
        'We’ll remind you in $from.',
      );
    }
    if (q.experienceSlug case final slug?) {
      return (
        null,
        AppButton(
          label: 'See times',
          size: AppButtonSize.small,
          onPressed: () => context.push(Routes.experience(slug)),
        ),
      );
    }
    if (q.kind == QuestKind.booked)
      return _remind(
        context,
        ref,
        q,
        'No host runs this one yet.',
        'We’ll tell you when you can book it.',
      );
    return (
      null,
      AppButton.secondary(
        label: 'Coming soon',
        size: AppButtonSize.small,
        onPressed: null,
      ),
    );
  }

  (String?, Widget) _remind(
    BuildContext context,
    WidgetRef ref,
    AreaQuest q,
    String help,
    String done,
  ) {
    final on =
        ref.watch(passportRemindersProvider).value?.contains(q.id) ?? false;
    return (
      on ? done : help,
      AppButton.secondary(
        size: AppButtonSize.small,
        label: on ? 'Reminder set' : 'Remind me',
        icon: on ? Icons.check_rounded : Icons.notifications_none_rounded,
        onPressed: on
            ? null
            : () => _save(
                context,
                ref,
                () =>
                    ref.read(passportRepositoryProvider).remindAboutQuest(q.id),
                done,
              ),
      ),
    );
  }
}

Future<void> showQuestPhoto(BuildContext context, AreaQuest q) =>
    BottomSheetX.show<void>(
      context,
      title: q.title,
      overNav: true,
      builder: (context) => SheetBody(
        child: AspectRatio(
          aspectRatio: 4 / 3,
          child: q.photoPath!.startsWith('data:')
              ? ClipRRect(
                  borderRadius: AppRadii.groupR,
                  child: Image.memory(
                    UriData.parse(q.photoPath!).contentAsBytes(),
                    fit: BoxFit.cover,
                    semanticLabel: 'Your photo from ${q.title}',
                  ),
                )
              : ExperienceImage(
                  url: q.photoPath!,
                  categoryId: 'heritage',
                  alt: 'Your photo from ${q.title}',
                  borderRadius: AppRadii.groupR,
                ),
        ),
      ),
    );
