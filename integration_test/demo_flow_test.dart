import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

import '../test/support/demo_flow.dart';

/// On-device run of the investor demo flow:
/// `flutter test integration_test/demo_flow_test.dart -d DEVICE_ID`
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Demo flow: login → split-pay booking → check-in → celebration → Passport 3 of 4', runDemoFlow);
}
