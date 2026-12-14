import '../../core/result.dart';
import '../models/models.dart';

enum ReviewFilter { all, withPhotos, fiveStar, critical, hostReplied }

class ExperienceReviewsVm {
  const ExperienceReviewsVm({
    required this.experience,
    required this.average,
    required this.totalCount,
    required this.distribution,
    required this.tagCounts,
    required this.reviews,
  });

  final Experience experience;
  final double average;

  /// Lifetime count (includes reviews from before Wanderture imported them).
  final int totalCount;
  final Map<int, int> distribution;
  final Map<String, int> tagCounts;
  final List<ReviewVm> reviews;
}

class ReviewToWriteVm {
  const ReviewToWriteVm({required this.booking, required this.experience, required this.endedAt, required this.coverImage});

  final Booking booking;
  final Experience experience;
  final DateTime endedAt;
  final String coverImage;
}

class MyReviewVm {
  const MyReviewVm({required this.review, required this.experience, required this.editableUntil, required this.coverImage});

  final Review review;
  final Experience experience;
  final DateTime editableUntil;
  final String coverImage;
}

abstract interface class ReviewRepository {
  Future<AppResult<ExperienceReviewsVm>> forExperience(String experienceId, {ReviewFilter filter});
  Stream<List<ReviewToWriteVm>> watchToWrite();
  Stream<List<MyReviewVm>> watchWritten();

  /// Returns XP awarded (30, once per booking).
  Future<AppResult<int>> submit({
    required String bookingId,
    required int rating,
    required List<String> tags,
    String? body,
    List<String> photoUrls,
    bool showName,
  });
  Future<AppResult<void>> edit(String reviewId, {required int rating, required List<String> tags, String? body, bool showName});
  Future<AppResult<void>> toggleHelpful(String reviewId);
  Future<AppResult<void>> report(String reviewId, String reason);
  Future<AppResult<void>> reply(String reviewId, String reply);
}
