import 'dart:io';

import 'package:experiences/widgets/app_lottie.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

void main() {
  for (final asset in <String>[AppLotties.confetti, AppLotties.successTick]) {
    test('$asset parses as a Lottie composition', () async {
      final bytes = File(asset).readAsBytesSync();
      final c = await LottieComposition.fromBytes(bytes);
      expect(c.duration, greaterThan(Duration.zero));
      expect(c.layers, isNotEmpty);
      expect(c.bounds.width, greaterThan(0));
    });
  }
}
