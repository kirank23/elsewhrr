import 'package:flutter_test/flutter_test.dart';

import '../support/demo_flow.dart';

/// Fast (VM) run of the investor demo flow; the same steps run on a device
/// in integration_test/demo_flow_test.dart.
void main() {
  testWidgets('Demo flow: login → split-pay booking → check-in → celebration → Passport 3 of 4', runDemoFlow);
}
