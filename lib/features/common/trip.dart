import 'package:add_2_calendar/add_2_calendar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../app/routes.dart';
import '../../core/extensions/datetime_x.dart';
import '../../core/extensions/host_x.dart';
import '../../data/enums/enums.dart';
import '../../data/models/models.dart';
import '../../data/providers.dart';
import '../../widgets/widgets.dart';
import 'customer_providers.dart';
import 'travel.dart';

/// How long before the start Mystery Saturday says where to meet.
const Duration _reveal = Duration(hours: 24);

bool meetingPointKnown(Experience e, DateTime startsAt, DateTime now) => !e.isMystery || !now.isBefore(startsAt.subtract(_reveal));

/// The mystery's own meeting point text never names the place.
String meetingPointText(Experience e, DateTime startsAt, DateTime now) => !e.isMystery
    ? e.meetingPointName
    : meetingPointKnown(e, startsAt, now)
    ? 'Revealed: tap for directions'
    : 'Revealed ${startsAt.subtract(_reveal).shortTime(now)}';

/// To the exact spot, or a search for the place's name when the host hasn't set
/// one: the position is then only the city centre.
Uri directionsUrl(Experience e, City? city) => Uri.https('www.google.com', '/maps/dir/', <String, String>{
  'api': '1',
  'destination': city == null || e.isMystery || isPlaced(e, city) ? '${e.meetingLat},${e.meetingLng}' : '${e.meetingPointName}, ${city.name}',
});

Future<void> openDirections(BuildContext context, Experience e) async {
  var ok = false;
  try {
    final cities = await ProviderScope.containerOf(context, listen: false).read(citiesProvider.future);
    ok = await launchUrl(directionsUrl(e, cities.where((c) => c.id == e.cityId).firstOrNull), mode: LaunchMode.externalApplication);
  } on Object {
    ok = false;
  }
  if (!ok && context.mounted) Toast.show(context, 'Couldn’t open Maps on this device.', kind: ToastKind.error);
}

Future<void> openTripGroup(BuildContext context, WidgetRef ref, String bookingId) async {
  final r = await ref.read(messagingRepositoryProvider).groupForBooking(bookingId);
  if (!context.mounted) return;
  r.fold((id) => context.push(Routes.thread(id)), (f) => Toast.show(context, f.message));
}

/// Opens the phone's calendar with the trip filled in, ready to save. [quiet]
/// when the guest didn't tap for it just now, so failing says nothing.
Future<void> addToCalendar(BuildContext context, BookingDetailVm vm, {bool quiet = false}) async {
  String? problem;
  try {
    final ok = await Add2Calendar.addEvent2Cal(
      Event(
        title: vm.experience.title,
        description: 'Elsewhrr booking ${vm.booking.code}. Host: ${vm.host.displayName}.',
        location: vm.experience.meetingPointName,
        startDate: vm.slot.startsAt.toLocal(),
        endDate: vm.slot.endsAt.toLocal(),
      ),
    );
    // Closing the calendar without saving also ends up here.
    if (!ok) problem = 'Not added to your calendar. The details are in My trips.';
  } on Object {
    problem = 'Calendar isn’t available on this device. The details are in My trips.';
  }
  if (problem != null && !quiet && context.mounted) Toast.show(context, problem);
}

/// Bookings whose calendar event opens once they're confirmed, by code.
final calendarOnConfirmProvider = NotifierProvider<CalendarOnConfirm, Set<String>>(CalendarOnConfirm.new);

class CalendarOnConfirm extends Notifier<Set<String>> {
  @override
  Set<String> build() => const <String>{};

  void want(String code) => state = <String>{...state, code};

  /// True once for a booking that asked.
  bool take(String code) {
    if (!state.contains(code)) return false;
    state = <String>{...state}..remove(code);
    return true;
  }
}

extension HostLiveStatusX on HostLiveStatus {
  /// On the host's buttons.
  String get hostLabel => switch (this) {
    HostLiveStatus.onTheWay => 'On my way',
    HostLiveStatus.runningLate => 'Running late',
    HostLiveStatus.atMeetingPoint => 'I’m here',
  };

  String forGuests(String host) => switch (this) {
    HostLiveStatus.onTheWay => '$host is on the way',
    HostLiveStatus.runningLate => '$host is running late',
    HostLiveStatus.atMeetingPoint => '$host is at the meeting point',
  };
}

/// "Ravi is on the way · 5:20 am", or that there's nothing yet.
String hostStatusLine(BookingDetailVm vm, DateTime now) {
  final host = vm.host.shortName;
  return switch ((vm.slot.hostStatus, vm.slot.hostStatusAt)) {
    (final s?, final at?) => '${s.forGuests(host)} · ${at.time}',
    _ when vm.slot.startsAt.isSameIstDay(now) => 'No update from $host yet',
    _ => '$host’s updates show here on the day',
  };
}
