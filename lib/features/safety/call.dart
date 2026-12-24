import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/extensions/host_x.dart';
import '../../data/models/models.dart';
import '../../widgets/widgets.dart';

/// Opens the phone's dialler with [number], or says [fallback].
Future<void> dial(BuildContext context, String number, {required String fallback}) async {
  var ok = false;
  try {
    ok = await launchUrl(Uri(scheme: 'tel', path: number));
  } on Object {
    ok = false;
  }
  if (!ok && context.mounted) Toast.show(context, fallback, kind: ToastKind.error);
}

/// The number that connects a guest and a host without showing either's own.
const String maskedNumber = '+918000000000';

Future<void> callHost(BuildContext context, Host host) async {
  final ok = await ConfirmDialog.show(
    context,
    title: 'Call ${host.shortName}?',
    message: 'Calls go through a masked number, so neither of you sees the other’s phone number.',
    confirmLabel: 'Call',
  );
  if (ok && context.mounted) await dial(context, maskedNumber, fallback: 'Calls aren’t available on this device. Try chat instead.');
}
