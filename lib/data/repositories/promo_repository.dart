import '../../core/result.dart';
import '../../domain/promos/promo_validator.dart';
import '../models/models.dart';

class PromoVm {
  const PromoVm({required this.promo, required this.usable, this.reason, this.usedByMe = 0, this.onHome = true});

  final PromoCode promo;

  /// Usable by this user in principle (dates, limits, first-booking).
  final bool usable;
  final String? reason;
  final int usedByMe;

  /// Shown under "Offers for you" on Home; chosen in the admin panel.
  final bool onHome;
}

abstract interface class PromoRepository {
  /// Codes the user can see (active and recently ended).
  Future<AppResult<List<PromoVm>>> myCodes();

  /// Live validation against a slot and guest count (validate-promo).
  Future<AppResult<PromoCheck>> validate(String code, {required String slotId, required int guests});
}
