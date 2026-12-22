import '../../core/money.dart';
import '../../core/extensions/datetime_x.dart';
import '../models/models.dart';
import '../repositories/experience_repository.dart';
import '../repositories/host_repository.dart';

/// Rule-based stand-ins for AI features. Deterministic, offline, and only
/// ever uses real data passed in.
class MockAi {
  const MockAi();

  static const Map<PlanVibe, Set<String>> _vibeCategories =
      <PlanVibe, Set<String>>{
        PlanVibe.chill: <String>{'wellness', 'workshops', 'walks'},
        PlanVibe.adventurous: <String>{'treks', 'water', 'camping'},
        PlanVibe.foodie: <String>{'food', 'walks'},
        PlanVibe.culture: <String>{'walks', 'workshops'},
        PlanVibe.outdoors: <String>{'treks', 'water', 'camping', 'wellness'},
        PlanVibe.nightlife: <String>{'nightlife', 'food'},
        PlanVibe.creative: <String>{'workshops', 'art'},
        PlanVibe.wellness: <String>{'wellness', 'walks'},
        PlanVibe.heritage: <String>{'walks', 'workshops'},
      };

  /// Builds one plan for every relevant open session.
  List<WeekendPlan> planWeekend(PlanRequest req, List<PlanItem> candidates) {
    final text = req.freeText.toLowerCase();
    double score(PlanItem c) {
      final e = c.card.experience;
      var s = e.ratingAvg;
      if (req.vibes.any((v) => _vibeCategories[v]!.contains(e.categoryId)))
        s += 2;
      final price = c.slot.deal?.dealPricePaise ?? e.pricePaise;
      if (price >= req.minBudgetPaise && price <= req.budgetPaise) s += 1.5;
      if (c.slot.deal != null) s += 0.5;
      if (req.who == PlanWho.solo && e.goodForSolo) s += 1;
      if (req.who == PlanWho.family &&
          (e.minAge ?? 0) <= 10 &&
          e.difficulty.dbValue != 'hard')
        s += 1;
      if (req.who == PlanWho.couple &&
          (e.categoryId == 'workshops' || e.tags.contains('date idea')))
        s += 1;
      for (final w in text.split(RegExp(r'\W+')).where((w) => w.length > 3)) {
        if ('${e.title} ${e.summary} ${e.tags.join(' ')}'
            .toLowerCase()
            .contains(w))
          s += 1.2;
      }
      return s;
    }

    final affordable = candidates.where((c) {
      final price = c.slot.deal?.dealPricePaise ?? c.card.experience.pricePaise;
      return price >= req.minBudgetPaise && price <= req.budgetPaise;
    }).toList()..sort((a, b) => score(b).compareTo(score(a)));
    final pool = affordable..sort((a, b) => score(b).compareTo(score(a)));
    if (pool.isEmpty) return const <WeekendPlan>[];

    final plans = <WeekendPlan>[];
    for (final c in pool) {
      final price = c.slot.deal?.dealPricePaise ?? c.card.experience.pricePaise;
      plans.add(
        WeekendPlan(
          title: c.card.experience.title,
          summary:
              '${c.slot.slot.startsAt.dayTime} · ${Money.format(price)} per person',
          items: <PlanItem>[
            PlanItem(card: c.card, slot: c.slot, reason: _reason(req, c)),
          ],
        ),
      );
    }
    return plans;
  }

  String _reason(PlanRequest req, PlanItem c) {
    final e = c.card.experience;
    final bits = <String>[];
    if (c.slot.deal != null)
      bits.add('${c.slot.deal!.percentOff}% off right now');
    if (e.ratingCount > 0)
      bits.add(
        'rated ${e.ratingAvg.toStringAsFixed(1)} by ${e.ratingCount} guests',
      );
    if (req.who == PlanWho.solo && e.goodForSolo)
      bits.add('great if you’re going solo');
    final vibe = req.vibes.isEmpty ? null : req.vibes.first;
    if (vibe != null && _vibeCategories[vibe]!.contains(e.categoryId))
      bits.add('fits your ${vibe.name} mood');
    bits.add(
      c.slot.seatsLeft == 1 ? '1 seat left' : '${c.slot.seatsLeft} seats left',
    );
    final first = bits.first;
    return '${first[0].toUpperCase()}${first.substring(1)}${bits.length > 1 ? ', ${bits.skip(1).join(', ')}' : ''}.';
  }

  /// Rough notes → a structured listing draft with missing-info flags.
  ListingSuggestion writeListing(String notes, {String? categoryId}) {
    final n = notes.trim();
    final lower = n.toLowerCase();
    final sentences = n
        .split(RegExp(r'(?<=[.!?])\s+|\n+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final first = sentences.isEmpty
        ? 'A local experience'
        : sentences.first.replaceAll(RegExp(r'[.!?]+$'), '');
    final words = first.split(RegExp(r'\s+'));
    final rawTitle = words.take(7).join(' ');
    final title = rawTitle.isEmpty
        ? 'Local experience'
        : rawTitle[0].toUpperCase() + rawTitle.substring(1);
    final summary = sentences.length > 1
        ? sentences[1]
        : 'A small-group experience led by a local host.';
    final description = <String>[
      ...sentences.take(4),
      if (sentences.length < 3) 'Your host shares stories and local tips along the way, and keeps the group small so everyone can ask questions.',
    ].join(' ');
    const keywordTags = <String, String>{
      'sunrise': 'sunrise',
      'sunset': 'sunset',
      'food': 'food',
      'chai': 'food',
      'fort': 'fort',
      'heritage': 'heritage',
      'history': 'history',
      'monsoon': 'monsoon',
      'rain': 'monsoon',
      'beach': 'beach',
      'kids': 'family friendly',
      'family': 'family friendly',
      'photo': 'photography',
      'craft': 'craft',
      'art': 'art',
      'night': 'evening',
    };
    final tags = <String>{
      for (final e in keywordTags.entries)
        if (lower.contains(e.key)) e.value,
    }.toList();
    if (categoryId != null && !tags.contains(categoryId)) tags.add(categoryId);
    final inclusions = <String>[
      'Local host',
      if (lower.contains('chai') || lower.contains('tea')) 'Cutting chai',
      if (lower.contains('breakfast')) 'Breakfast',
      if (lower.contains('lunch')) 'Lunch',
      if (lower.contains('snack')) 'Snacks',
      if (lower.contains('ticket') || lower.contains('entry')) 'Entry tickets',
      if (lower.contains('gear') || lower.contains('equipment'))
        'All equipment',
    ];
    final missing = <String>[
      if (!lower.contains('meet') &&
          !lower.contains('start at') &&
          !lower.contains('station'))
        'Where do guests meet you?',
      if (!lower.contains('bring') && !lower.contains('wear'))
        'What should guests bring or wear?',
      if (!RegExp(r'(₹|rs\.?|inr|rupees)\s?\d|\d+\s?(₹|rs|rupees)')
          .hasMatch(lower))
        'How much does it cost per person?',
      if (!RegExp(r'\d+\s?(hours?|hrs?|h\b|minutes?|mins?)').hasMatch(lower))
        'How long does it last?',
      if (!lower.contains('cancel'))
        'Your cancellation policy (24 hours is standard)',
      if (RegExp(r'cliff|river|swim|night trek|alcohol').hasMatch(lower))
        'Add a safety briefing for the risky parts',
    ];
    return ListingSuggestion(
      title: title,
      summary: summary,
      description: description,
      inclusions: inclusions,
      tags: tags,
      missing: missing,
    );
  }

  /// Picks the best FAQ for a question (keyword overlap).
  FaqArticle? bestFaq(String question, List<FaqArticle> faqs) {
    final q = _tokens(question);
    if (q.isEmpty) return null;
    FaqArticle? best;
    var bestScore = 0.0;
    for (final f in faqs) {
      final t = _tokens('${f.title} ${f.title} ${f.bodyMd}');
      final overlap = q.where(t.contains).length;
      final s = overlap / q.length + (f.isPopular ? 0.05 : 0);
      if (s > bestScore) {
        bestScore = s;
        best = f;
      }
    }
    return bestScore >= 0.25 ? best : null;
  }

  static const Set<String> _stop = <String>{
    'the',
    'a',
    'an',
    'is',
    'are',
    'my',
    'i',
    'to',
    'of',
    'and',
    'for',
    'in',
    'on',
    'it',
    'can',
    'how',
    'what',
    'do',
    'does',
    'with',
    'me',
    'when',
    'why',
    'will',
    'be',
    'was',
    'have',
    'has',
    'you',
    'your',
  };

  Set<String> _tokens(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r'[^a-z0-9 ]'), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.length > 2 && !_stop.contains(w))
      .map(
        (w) =>
            w.endsWith('s') && w.length > 4 ? w.substring(0, w.length - 1) : w,
      )
      .toSet();
}
