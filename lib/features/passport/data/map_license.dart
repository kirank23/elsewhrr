import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Puts the ward boundaries' licence (CC BY-SA 2.5 India) on the app's
/// licences page. The text is read only when that page opens.
void registerMapLicense() => LicenseRegistry.addLicense(() async* {
  yield LicenseEntryWithLineBreaks(const <String>['Mumbai ward boundaries (DataMeet)'], await rootBundle.loadString('assets/passport/ATTRIBUTION.md'));
});
