import 'package:experiences/core/money.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('format uses Indian grouping and drops zero paise', () {
    expect(Money.format(287700), '₹2,877');
    expect(Money.format(10000000), '₹1,00,000');
    expect(Money.format(1234567800), '₹1,23,45,678');
    expect(Money.format(1250), '₹12.50');
    expect(Money.format(5), '₹0.05');
    expect(Money.format(0), '₹0');
    expect(Money.format(-7200), '-₹72');
    expect(Money.format(20000, showPlus: true), '+₹200');
  });

  test('compact for dashboards', () {
    expect(Money.compact(84000000), '₹8.4L');
    expect(Money.compact(1200000000), '₹1.2Cr');
    expect(Money.compact(1250000), '₹12.5K');
    expect(Money.compact(1000000), '₹10K');
    expect(Money.compact(89900), '₹899');
  });

  test('floorToRupee and roundToRupee', () {
    expect(Money.floorToRupee(71920), 71900);
    expect(Money.floorToRupee(71900), 71900);
    expect(Money.floorToRupee(99), 0);
    expect(Money.roundToRupee(64728), 64700);
    expect(Money.roundToRupee(64750), 64800);
    expect(Money.roundToRupee(64749), 64700);
  });

  test('divRoundHalfUp', () {
    expect(Money.divRoundHalfUp(5, 2), 3);
    expect(Money.divRoundHalfUp(7, 3), 2);
    expect(Money.divRoundHalfUp(-5, 2), -2);
    expect(Money.divRoundHalfUp(-7, 2), -3);
  });

  test('formatBps', () {
    expect(Money.formatBps(1800), '18%');
    expect(Money.formatBps(1550), '15.5%');
    expect(Money.formatBps(1525), '15.25%');
    expect(Money.formatBps(5), '0.05%');
  });

  test('groupIndian', () {
    expect(Money.groupIndian(999), '999');
    expect(Money.groupIndian(1000), '1,000');
    expect(Money.groupIndian(100000), '1,00,000');
    expect(Money.groupIndian(-123456), '-1,23,456');
  });
}
