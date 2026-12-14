import '../../core/result.dart';
import '../models/models.dart';

enum ListingQueueFilter { all, newListing, bigEdit, spotCheck }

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
  Stream<List<ListingReviewVm>> watchQueue({ListingQueueFilter filter});
  Stream<List<ListingReviewVm>> watchDecided();
  Future<AppResult<void>> approve(String reviewId);
  Future<AppResult<void>> requestChanges(String reviewId, List<Map<String, dynamic>> changes);
  Future<AppResult<void>> reject(String reviewId, String reason);
}
