import 'package:elsewhrr/theme/theme.dart';
import 'package:elsewhrr/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  for (final scale in <double>[1, 1.3, 2]) {
    testWidgets('The rating is as tall as the text beside it at ${scale}x', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: MediaQuery(
            data: MediaQueryData(textScaler: TextScaler.linear(scale)),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text('4.96', style: AppText.smallMuted),
                Text.rich(TextSpan(children: <InlineSpan>[starRatingSpan('4.96', AppText.smallMuted)])),
              ],
            ),
          ),
        ),
      );
      final beside = tester.getRect(find.text('4.96').first);
      final rating = tester.getRect(find.text('4.96').last);
      expect(rating.height, moreOrLessEquals(beside.height, epsilon: 1));
      expect(rating.width, moreOrLessEquals(beside.width, epsilon: 1));
    });
  }
}
