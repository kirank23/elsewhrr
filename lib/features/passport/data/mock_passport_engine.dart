import '../../../core/extensions/datetime_x.dart';
import '../../../core/ids.dart';
import '../../../core/result.dart';
import '../../../data/enums/enums.dart';
import '../../../data/mock/functions/function_base.dart';
import '../../../data/mock/functions/gamification_functions.dart';
import '../../../data/mock/mock_database.dart';
import '../../../data/models/models.dart';
import '../../../domain/gamification/xp_rules.dart';
import '../domain/area_progress.dart';
import '../domain/area_quest.dart';
import '../domain/check_in.dart';

/// Stands in for the server: decides what counts, which stamp it earns and
/// the gold reward. Mock mode only; the app never decides any of this.
class MockPassportEngine extends MockFunction {
  MockPassportEngine(super.backend, this.awardXp);

  final AwardXpFn awardXp;

  @override
  String get name => 'passport-check-in';

  PassportRules get rules => PassportRules.fromJson(
    Map<String, dynamic>.from(
      db.appConfig.require('passport_rules').value as Map,
    ),
  );

  Area areaBySlug(String slug) {
    final a = db.areas.firstWhere((a) => a.slug == slug);
    if (a == null)
      throw const AppFailure.notFound('We couldn’t find that area.');
    return a;
  }

  List<AreaQuestRow> liveQuests(String areaId, [String? userId]) =>
      db.areaQuests
          .where(
            (q) =>
                q.areaId == areaId &&
                q.isLive,
          )
          .toList()
        ..sort((a, b) {
          if (userId == null) return a.sortOrder.compareTo(b.sortOrder);
          final byUser = _rank(userId, a.id).compareTo(_rank(userId, b.id));
          return byUser == 0 ? a.sortOrder.compareTo(b.sortOrder) : byUser;
        });

  AreaStatus statusOf(Area a) =>
      backend.areaIsOpen(a) ? AreaStatus.live : AreaStatus.comingSoon;

  /// Everything the person did in an area, retired quests included.
  List<QuestCompletion> completions(String? userId, String areaId) =>
      db.userAreaQuestCompletions.where(
        (c) =>
            c.userId == userId &&
            db.areaQuests.get(c.questId)?.areaId == areaId &&
            db.areaQuests.get(c.questId)?.isLive != false,
      );

  AreaProgress progress(String? userId, Area a) {
    final n = completions(userId, a.id).length;
    final gold =
        db.userAreaStamps.get('$userId|${a.id}')?.tier == StampTier.gold;
    final areaRules = rules.forQuestCount(liveQuests(a.id).length);
    return AreaProgress(
      areaId: a.slug,
      // A finished area never goes back to coming soon.
      status: gold ? AreaStatus.live : statusOf(a),
      completed: n,
      tier: areaRules.tierFor(n, wasGold: gold),
      rules: areaRules,
    );
  }

  AreaQuest quest(AreaQuestRow q, String? userId) {
    final done = db.userAreaQuestCompletions.get('$userId|${q.id}');
    final experience = q.experienceId == null
        ? null
        : db.experiences.get(q.experienceId!);
    return AreaQuest(
      id: q.id,
      areaId: db.areas.require(q.areaId).slug,
      sort: q.sortOrder,
      title: q.title,
      kind: switch (q.kind) {
        AreaQuestKind.booked => QuestKind.booked,
        AreaQuestKind.selfGuided => QuestKind.selfGuided,
        AreaQuestKind.seasonal => QuestKind.seasonal,
        AreaQuestKind.social => QuestKind.social,
      },
      meta: q.meta,
      experienceSlug: experience?.slug,
      place: (experience?.meetingLat ?? q.lat) == null ||
              (experience?.meetingLng ?? q.lng) == null
          ? null
          : QuestPlace(
              lat: experience?.meetingLat ?? q.lat!,
              lng: experience?.meetingLng ?? q.lng!,
              radiusM: q.radiusM,
            ),
      season: q.seasonMonths == null ? null : QuestSeason(q.seasonMonths!),
      completedAt: done?.completedAt,
      photoPath: done?.photoPath,
    );
  }

  int _rank(String userId, String questId) {
    var hash = 2166136261;
    for (final codeUnit in '$userId:$questId'.codeUnits) {
      hash ^= codeUnit;
      hash = (hash * 16777619) & 0x7fffffff;
    }
    return hash;
  }

  /// A self-guided check-in. The position is used here and then dropped.
  CheckInResult checkIn(String userId, CheckInRequest r) {
    final row = db.areaQuests.get(r.questId);
    if (row == null ||
        !row.isLive ||
        statusOf(db.areas.require(row.areaId)) != AreaStatus.live) {
      throw const AppFailure.notFound('This quest isn’t open right now.');
    }
    if (row.kind == AreaQuestKind.booked ||
        row.kind == AreaQuestKind.social ||
        row.experienceId != null) {
      throw const AppFailure.validation(
        'This quest counts when your host checks you in.',
      );
    }
    final checked = CheckInRules.evaluate(quest(row, userId), r, now.ist);
    if (!checked.ok) return checked;
    return complete(
      userId,
      row,
      QuestCompletionSource.checkIn,
      photoPath: r.photoPath,
      photoPublic: r.photoPublic && r.peopleConsent && r.photoPath != null,
      peopleConsent: r.peopleConsent,
    );
  }

  /// Counts a quest once and moves the stamp.
  CheckInResult complete(
    String userId,
    AreaQuestRow q,
    QuestCompletionSource source, {
    String? photoPath,
    bool photoPublic = false,
    bool peopleConsent = false,
  }) {
    if (db.userAreaQuestCompletions.contains('$userId|${q.id}'))
      return const CheckInResult(CheckInOutcome.alreadyDone);
    if (q.seasonMonths != null && !q.seasonMonths!.contains(now.ist.month))
      return const CheckInResult(CheckInOutcome.outOfSeason);
    final area = db.areas.require(q.areaId);
    final before = progress(userId, area);
    db.userAreaQuestCompletions.put(
      QuestCompletion(
        userId: userId,
        questId: q.id,
        completedAt: now,
        source: source,
        photoPath: photoPath,
        photoPublic: photoPublic,
        peopleConsent: peopleConsent,
      ),
    );
    final after = progress(userId, area);
    final up = after.tier != before.tier;
    if (up) _stamp(userId, area, after.tier);
    if (up && after.isGold) {
      awardXp(userId, XpSource.quest, XpRules.areaGold, refId: area.id);
      notify(
        userId,
        NotificationType.quest,
        '${area.shortName} is gold',
        'Your stamp and reward are in your Passport.',
        '/passport/area/${area.slug}',
      );
    } else {
      final next = after.next;
      notify(
        userId,
        NotificationType.quest,
        up
            ? '${after.tier.label} in ${area.shortName}'
            : '${area.shortName}: ${after.completed} of ${after.rules.goldAt}',
        next == null
            ? '${q.title} is done.'
            : '${q.title} is done. ${after.toNext} more to ${next.label}.',
        '/passport/area/${area.slug}',
      );
    }
    return CheckInResult(
      CheckInOutcome.ok,
      completed: after.completed,
      tier: after.tier,
      tierUp: up,
    );
  }

  /// After the numbers change: anyone who now has enough gets the stamp, and
  /// the gold reward. Gold is never taken back.
  void restamp() {
    final pairs = <(String, String)>{
      for (final c in db.userAreaQuestCompletions.all)
        (c.userId, db.areaQuests.require(c.questId).areaId),
    };
    for (final (user, areaId) in pairs) {
      final area = db.areas.require(areaId);
      final had = db.userAreaStamps.get('$user|$areaId')?.tier;
      final p = progress(user, area);
      if (p.tier == Tier.none || had == StampTier.gold) continue;
      if (had?.name != p.tier.name) _stamp(user, area, p.tier);
    }
  }

  void _stamp(String userId, Area area, Tier tier) {
    final gold = tier == Tier.gold;
    db.userAreaStamps.put(
      UserAreaStamp(
        userId: userId,
        areaId: area.id,
        tier: switch (tier) {
          Tier.gold => StampTier.gold,
          Tier.silver => StampTier.silver,
          _ => StampTier.bronze,
        },
        goldAt: gold ? now : null,
        rewardPromoId: gold ? _reward(area).id : null,
      ),
    );
  }

  /// A single-use code only this person can use.
  PromoCode _reward(Area area) {
    final r = rules;
    return db.promoCodes.put(
      PromoCode(
        id: Ids.uuid(),
        code: 'GOLD${Ids.token(8).toUpperCase()}',
        title: '${area.shortName} gold reward',
        description:
            'For completing ${area.name} in your Passport. Works on any experience.',
        type: PromoType.fixed,
        amountOffPaise: r.rewardPaise,
        totalLimit: 1,
        requiresEntitlement: true,
        startsAt: now,
        endsAt: now.add(Duration(days: r.rewardDays)),
      ),
    );
  }

  /// A host checked someone in: booked quests count for them, and the social
  /// quest for everyone there with three or more friends. Returns what moved
  /// for [userId].
  ({Area area, AreaMove move})? onHostCheckIn(String userId, Booking booking) {
    ({Area area, AreaMove move})? mine;
    void count(String user, AreaQuestRow q, QuestCompletionSource source) {
      final area = db.areas.require(q.areaId);
      if (statusOf(area) != AreaStatus.live) return;
      final r = complete(user, q, source);
      if (!r.ok || user != userId) return;
      final gold = r.tierUp && r.tier == Tier.gold;
      final now = progress(user, area);
      mine = (
        area: area,
        move: AreaMove(
          label:
              '${now.shown}/${now.rules.goldAt}',
          stamp: r.tierUp ? r.tier!.label : mine?.move.stamp,
          xp: (mine?.move.xp ?? 0) + (gold ? XpRules.areaGold : 0),
        ),
      );
    }

    for (final q in db.areaQuests.where(
      (q) => q.isLive && q.experienceId == booking.experienceId,
    )) {
      count(userId, q, QuestCompletionSource.booking);
    }
    final hood = db.experiences.require(booking.experienceId).neighbourhoodId;
    final areaId = hood == null ? null : db.neighbourhoods.get(hood)?.areaId;
    if (areaId == null) return mine;
    final social = db.areaQuests.where(
      (q) => q.isLive && q.areaId == areaId && q.kind == AreaQuestKind.social,
    );
    if (social.isEmpty) return mine;
    final there = <String>{
      for (final g in db.bookingGuests.where(
        (g) => g.bookingId == booking.id && g.status == GuestStatus.checkedIn,
      ))
        ?g.userId,
    };
    for (final person in there) {
      final friends = db.friendships.where(
        (f) =>
            (f.userA == person && there.contains(f.userB)) ||
            (f.userB == person && there.contains(f.userA)),
      );
      if (friends.length < 3) continue;
      for (final q in social) {
        count(person, q, QuestCompletionSource.social);
      }
    }
    return mine;
  }
}

/// How an area moved at a host check-in.
class AreaMove {
  const AreaMove({required this.label, this.stamp, this.xp = 0});

  final String label;
  final String? stamp;
  final int xp;
}
