import 'package:elsewhrr/core/responsive.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('keeps phone scaling bounded around the reference width', () {
    expect(AppResponsive.scaleForWidth(320), AppResponsive.minScale);
    expect(AppResponsive.scaleForWidth(390), 1);
    expect(AppResponsive.scaleForWidth(480), AppResponsive.maxScale);
  });
}
