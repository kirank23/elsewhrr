import '../../core/result.dart';
import '../models/models.dart';

abstract interface class WishlistRepository {
  Stream<Set<String>> watchIds();
  Stream<List<ExperienceCardVm>> watchCards();
  Future<AppResult<bool>> toggle(String experienceId);

  /// Saves without ever removing: used when the heart was tapped signed out.
  Future<AppResult<bool>> add(String experienceId);
}
