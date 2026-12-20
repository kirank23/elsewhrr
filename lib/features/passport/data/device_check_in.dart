import 'dart:async';
import 'dart:io';

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

import '../domain/area_quest.dart';

enum LocateProblem {
  /// No permission, or location is off.
  denied,

  /// No reading within the time limit.
  timeout,
}

/// One reading. Used for a single check-in, never saved or logged.
typedef SpotReading = ({double lat, double lng, double accuracyM, bool isMocked});

/// The phone's location and camera, behind one small door so tests and the
/// demo can stand in for them.
abstract interface class CheckInDevice {
  Future<(SpotReading?, LocateProblem?)> locate(QuestPlace place);

  /// A fresh photo from the camera, ready to upload. Null when cancelled.
  Future<Uint8List?> takePhoto();

  /// Keeps the photo and returns where it is.
  Future<String> savePhoto(String questId, Uint8List jpeg);

  Future<void> openSettings();
}

class PhoneCheckInDevice implements CheckInDevice {
  const PhoneCheckInDevice();

  static const Duration timeLimit = Duration(seconds: 15);

  @override
  Future<(SpotReading?, LocateProblem?)> locate(QuestPlace place) async {
    try {
      if (!await Geolocator.isLocationServiceEnabled()) return (null, LocateProblem.denied);
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.denied || p == LocationPermission.deniedForever) return (null, LocateProblem.denied);
      final at = await Geolocator.getCurrentPosition(locationSettings: const LocationSettings(timeLimit: timeLimit));
      return ((lat: at.latitude, lng: at.longitude, accuracyM: at.accuracy, isMocked: at.isMocked), null);
    } on TimeoutException {
      return (null, LocateProblem.timeout);
    } on LocationServiceDisabledException {
      return (null, LocateProblem.denied);
    } on PermissionDeniedException {
      return (null, LocateProblem.denied);
    }
  }

  @override
  Future<Uint8List?> takePhoto() async {
    final file = await ImagePicker().pickImage(source: ImageSource.camera, requestFullMetadata: false);
    if (file == null) return null;
    final raw = await file.readAsBytes();
    // The camera's copy still holds its location data.
    if (!kIsWeb) unawaited(File(file.path).delete().then((_) {}, onError: (_) {}));
    return compute(cleanPhoto, raw);
  }

  @override
  Future<String> savePhoto(String questId, Uint8List jpeg) => _savePhoto(questId, jpeg);

  @override
  Future<void> openSettings() => AppSettings.openAppSettings();
}

/// Turns on in Demo controls: the phone "is" at the quest.
class DemoCheckInDevice implements CheckInDevice {
  const DemoCheckInDevice();

  @override
  Future<(SpotReading?, LocateProblem?)> locate(QuestPlace place) async => ((lat: place.lat, lng: place.lng, accuracyM: 12.0, isMocked: false), null);

  @override
  Future<Uint8List?> takePhoto() async {
    final image = img.Image(width: 640, height: 480);
    img.fill(image, color: img.ColorRgb8(169, 212, 255));
    img.fillCircle(image, x: 480, y: 130, radius: 60, color: img.ColorRgb8(255, 194, 51));
    img.fillRect(image, x1: 0, y1: 330, x2: 640, y2: 480, color: img.ColorRgb8(155, 224, 176));
    return img.encodeJpg(image, quality: 80);
  }

  @override
  Future<String> savePhoto(String questId, Uint8List jpeg) => _savePhoto(questId, jpeg);

  @override
  Future<void> openSettings() async {}
}

/// At most 1600 px on the long side, JPEG quality 80, with every bit of EXIF
/// (which holds GPS) removed. Null when the bytes aren't a picture.
Uint8List? cleanPhoto(Uint8List raw) {
  final decoded = img.decodeImage(raw);
  if (decoded == null) return null;
  var out = img.bakeOrientation(decoded);
  const longest = 1600;
  if (out.width > longest || out.height > longest) {
    out = out.width >= out.height ? img.copyResize(out, width: longest) : img.copyResize(out, height: longest);
  }
  out
    ..exif = img.ExifData()
    ..iccProfile = null
    ..textData = null;
  return img.encodeJpg(out, quality: 80);
}

/// Keeps a check-in photo in the app's own folder and returns its URL. The
/// real backend uploads it to the private `passport-photos` bucket instead.
Future<String> _savePhoto(String questId, Uint8List jpeg) async {
  if (kIsWeb) return Uri.dataFromBytes(jpeg, mimeType: 'image/jpeg').toString();
  final dir = Directory('${(await getApplicationDocumentsDirectory()).path}/passport');
  await dir.create(recursive: true);
  final file = File('${dir.path}/$questId.jpg');
  await file.writeAsBytes(jpeg, flush: true);
  return Uri.file(file.path).toString();
}
