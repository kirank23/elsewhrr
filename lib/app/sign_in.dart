import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../data/providers.dart';
import 'routes.dart';

/// Asks a signed-out visitor to sign in, then brings them back to the screen
/// they were on, with its state intact. Returns true once there is an account
/// to act with, so in-place actions (saving) can finish straight away.
Future<bool> requireSignIn(BuildContext context, WidgetRef ref, SignInReason reason) async {
  final auth = ref.read(authRepositoryProvider);
  final s = auth.currentSession;
  if (s == null) {
    await context.push<bool>(Routes.signIn(reason: reason));
  } else if (s.needsProfileSetup) {
    await context.push<bool>(Routes.setup);
  }
  final after = auth.currentSession;
  return after != null && !after.needsProfileSetup;
}

/// Opens Checkout. A visitor signs in first and lands back on the page they
/// were on, with their date still picked.
Future<void> openCheckout(BuildContext context, WidgetRef ref, String slotId, {int? guests}) async {
  final s = ref.read(authRepositoryProvider).currentSession;
  if (s == null || s.needsProfileSetup) {
    await requireSignIn(context, ref, SignInReason.book);
  } else {
    await context.push(Routes.checkout(slotId, guests: guests));
  }
}

/// Leaves a sign-in screen (Login or Profile setup) once its job is done.
/// On top of another screen: opens [from], or returns to the screen below.
/// On its own: goes to [from], or the user's first screen.
void finishSignIn(BuildContext context, {String? from}) {
  if (!context.canPop()) {
    context.go(from ?? Routes.root);
  } else if (from != null) {
    context.pushReplacement(from);
  } else {
    context.pop(true);
  }
}
