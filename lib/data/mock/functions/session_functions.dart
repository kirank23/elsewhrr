import '../../repositories/auth_repository.dart';
import '../mock_database.dart';
import 'function_base.dart';

/// `my_session_state()`: which screen opens first. A profile counts as
/// onboarded once Profile setup has saved a name.
class MySessionStateFn extends MockFunction {
  MySessionStateFn(super.backend);

  @override
  String get name => 'my_session_state';

  SessionState call(String? userId) {
    final onboarded = userId != null && (db.profiles.get(userId)?.fullName.trim().isNotEmpty ?? false);
    return SessionState(
      signedIn: userId != null,
      onboarded: onboarded,
      startScreen: userId == null
          ? StartScreen.welcome
          : onboarded
          ? StartScreen.home
          : StartScreen.profileSetup,
      roles: userId == null ? const {} : backend.rolesOf(userId),
      hostId: userId == null ? null : db.hosts.firstWhere((h) => h.userId == userId)?.id,
    );
  }
}
