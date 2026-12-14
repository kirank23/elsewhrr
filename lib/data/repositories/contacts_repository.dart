import '../../core/result.dart';

/// One entry from the phone's address book.
class DeviceContact {
  const DeviceContact({required this.name, required this.phoneE164});

  final String name;
  final String phoneE164;
}

/// Reads the device address book (after asking permission). Real
/// implementation: a contacts plugin; mock: a fixed demo address book.
abstract interface class ContactsRepository {
  Future<AppResult<List<DeviceContact>>> readContacts();
}
