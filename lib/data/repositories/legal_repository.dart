import '../../core/result.dart';
import '../enums/enums.dart';
import '../models/models.dart';

abstract interface class LegalRepository {
  Future<AppResult<List<LegalDocument>>> latest();
  Future<AppResult<LegalDocument>> document(LegalDocType type);
  Future<AppResult<void>> acceptAll();
  Future<AppResult<bool>> needsAcceptance();
}
