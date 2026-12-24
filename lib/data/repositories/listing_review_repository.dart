import '../../core/result.dart';
import '../models/models.dart';
import '../../core/paging.dart';

enum ListingQueueFilter { all, newListing, bigEdit, spotCheck }

/// Listings waiting for review, or already decided. Dates are days in India,
/// both included: when it was sent in, or when it was decided.
class ListingReviewQuery {
  const ListingReviewQuery({this.filter = ListingQueueFilter.all, this.decided = false, this.text = '', this.from, this.to, this.page = 0});

  final ListingQueueFilter filter;
  final bool decided;

  /// Listing title or host name.
  final String text;
  final DateTime? from;
  final DateTime? to;
  final int page;

  @override
  bool operator ==(Object other) =>
      other is ListingReviewQuery &&
      other.filter == filter &&
      other.decided == decided &&
      other.text == text &&
      other.from == from &&
      other.to == to &&
      other.page == page;

  @override
  int get hashCode => Object.hash(filter, decided, text, from, to, page);
}

class ListingReviewVm {
  const ListingReviewVm({
    required this.review,
    required this.experience,
    required this.hostName,
    required this.version,
    this.liveVersion,
    required this.changeKind,
    required this.waiting,
  });

  final ListingReview review;
  final Experience experience;
  final String hostName;
  final ExperienceVersion version;
  final ExperienceVersion? liveVersion;
  final String changeKind;
  final Duration waiting;

  /// Snake_case keys whose values differ from the live version.
  List<String> get changedFields {
    final live = liveVersion?.snapshot;
    if (live == null) return const <String>[];
    final now = version.snapshot;
    return <String>[
      for (final k in now.keys)
        if (!const <String>{'updated_at', 'live_version_id', 'status'}.contains(k) && '${now[k]}' != '${live[k]}') k,
    ];
  }
}

abstract interface class ListingReviewRepository {
  /// Waiting: oldest first. Decided: newest first.
  Stream<Paged<ListingReviewVm>> watchReviews(ListingReviewQuery query);
  Stream<ListingReviewVm?> watchReview(String reviewId);

  /// The next listing waiting after this one, going round to the oldest; null
  /// when no other is waiting.
  Stream<String?> watchNextWaiting(String reviewId);
  Future<AppResult<void>> approve(String reviewId);
  Future<AppResult<void>> requestChanges(String reviewId, List<Map<String, dynamic>> changes);
  Future<AppResult<void>> reject(String reviewId, String reason);
}
