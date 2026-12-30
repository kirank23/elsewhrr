import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/routes.dart';
import '../../app/sign_in.dart';
import '../../core/sounds.dart';
import '../../data/models/views/views.dart';
import '../../data/providers.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';
import 'travel.dart';

/// [ExperienceCard] wired to navigation and the live wishlist.
class ExperienceTile extends ConsumerWidget {
  const ExperienceTile({super.key, required this.vm, this.compact = false, this.width, this.heroScope = '', this.durationLine = false, this.ticket});

  final ExperienceCardVm vm;
  final bool compact;
  final double? width;
  final String heroScope;
  final bool durationLine;

  /// Drawn as a ticket of this size; null keeps the photo card.
  final TicketSize? ticket;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = vm.experience.id;
    final wished = ref.watch(wishlistIdsProvider.select((v) => v.value?.contains(id) ?? vm.isWishlisted));
    final card = ExperienceCardVm(
      experience: vm.experience,
      category: vm.category,
      city: vm.city,
      hostName: vm.hostName,
      coverImage: vm.coverImage,
      nextSlot: vm.nextSlot,
      areaName: vm.areaName,
      isWishlisted: wished,
      isNew: vm.isNew,
      friendsGoing: vm.friendsGoing,
    );
    void open() => context.push(Routes.experience(vm.experience.slug), extra: heroScope);
    void save() => toggleWishlist(context, ref, id, wasWished: wished);
    final travel = vm.travelLineFrom(ref.watch(sharedPositionProvider), short: true);
    if (ticket case final size?) {
      return ExperienceTicket(
        vm: card,
        size: size,
        heroScope: heroScope,
        durationLine: durationLine,
        now: watchNow(ref),
        travel: travel,
        onTap: open,
        onWishlist: save,
      );
    }
    return ExperienceCard(
      vm: card,
      compact: compact,
      width: width,
      heroScope: heroScope,
      durationLine: durationLine,
      now: watchNow(ref),
      travel: travel,
      onTap: open,
      onWishlist: save,
    );
  }
}

/// Returns whether it is saved now, or null if nothing changed. [quiet] leaves
/// out the message when the screen already shows the result; errors still show.
Future<bool?> toggleWishlist(BuildContext context, WidgetRef ref, String experienceId, {required bool wasWished, bool quiet = false}) async {
  final repo = ref.read(wishlistRepositoryProvider);
  final s = ref.read(authRepositoryProvider).currentSession;
  final visitor = s == null || s.needsProfileSetup;
  if (visitor && !await requireSignIn(context, ref, SignInReason.save)) {
    return null;
  }
  // A visitor can't see what their account already saved, so never remove.
  final r = visitor ? await repo.add(experienceId) : await repo.toggle(experienceId);
  final now = r.fold<bool?>((saved) => saved, (_) => null);
  if (now ?? false) Sounds.play(Sounds.heart);
  if (!context.mounted || (quiet && now != null)) return now;
  r.fold(
    (saved) => Toast.show(
      context,
      saved ? 'Saved to your wishlist. We’ll tell you about deals.' : 'Removed from your wishlist',
      kind: saved ? ToastKind.success : ToastKind.info,
      actionLabel: saved ? 'View' : null,
      onAction: saved ? () => context.push(Routes.wishlist) : null,
    ),
    (f) => Toast.show(context, f.message, kind: ToastKind.error),
  );
  return now;
}

/// Grid of tall photo cards: two columns on phones, more on wide screens, one
/// when large text leaves no room for two.
class ExperienceGrid extends StatelessWidget {
  const ExperienceGrid({super.key, required this.items, required this.scope, this.header, this.bottomPadding = AppSpacing.huge});

  final List<ExperienceCardVm> items;
  final String scope;
  final Widget? header;
  final double bottomPadding;

  static int columnsFor(double width, double textScale) =>
      ((width - AppSpacing.page * 2) / (150 * textScale)).floor().clamp(1, width >= Breakpoints.expanded ? 4 : (width >= Breakpoints.compact ? 3 : 2));

  /// Its shape while it loads.
  static Widget skeleton(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return SkeletonGrid(columnsFor: (w) => columnsFor(w, scale));
  }

  @override
  Widget build(BuildContext context) {
    final scale = MediaQuery.textScalerOf(context).scale(1);
    return LayoutBuilder(
      builder: (context, c) {
        final columns = columnsFor(c.maxWidth, scale);
        return CustomScrollView(
          slivers: <Widget>[
            if (header != null)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.sm, AppSpacing.page, 0),
                sliver: SliverToBoxAdapter(child: header),
              ),
            SliverPadding(
              padding: EdgeInsets.fromLTRB(AppSpacing.page, AppSpacing.md, AppSpacing.page, bottomPadding),
              // Rows as tall as their cards, so long titles and large text fit.
              sliver: SliverList.builder(
                itemCount: (items.length / columns).ceil(),
                itemBuilder: (context, row) => Padding(
                  padding: EdgeInsets.only(top: row == 0 ? 0 : AppSpacing.lg),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      for (var i = row * columns; i < (row + 1) * columns; i++) ...<Widget>[
                        if (i > row * columns) const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: i < items.length
                              ? StaggerIn(
                                  index: i,
                                  child: ExperienceTile(vm: items[i], heroScope: scope),
                                )
                              : const SizedBox.shrink(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
