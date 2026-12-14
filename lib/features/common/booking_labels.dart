import 'package:flutter/material.dart';

import '../../data/enums/enums.dart';
import '../../theme/theme.dart';
import '../../widgets/widgets.dart';

/// Human labels and pills for booking states.
extension BookingStatusX on BookingStatus {
  String get label => switch (this) {
    BookingStatus.pendingPayment => 'Payment pending',
    BookingStatus.awaitingFriends => 'Waiting for friends',
    BookingStatus.confirmed => 'Confirmed',
    BookingStatus.completed => 'Completed',
    BookingStatus.cancelledByUser => 'Cancelled',
    BookingStatus.cancelledByHost => 'Cancelled by host',
    BookingStatus.expired => 'Hold expired',
  };

  bool get isUpcomingLike => this == BookingStatus.pendingPayment || this == BookingStatus.awaitingFriends || this == BookingStatus.confirmed;

  bool get isCancelledLike => this == BookingStatus.cancelledByUser || this == BookingStatus.cancelledByHost || this == BookingStatus.expired;

  StatusPill get pill => switch (this) {
    BookingStatus.confirmed => StatusPill(label: label, color: AppColors.successLight, textColor: AppColors.success, icon: Icons.check_circle_rounded),
    BookingStatus.completed => StatusPill(label: label, color: AppColors.skyLight, icon: Icons.flag_rounded),
    BookingStatus.pendingPayment || BookingStatus.awaitingFriends => StatusPill(label: label, icon: Icons.schedule_rounded),
    _ => StatusPill(label: label, color: AppColors.dangerLight, textColor: AppColors.danger, icon: Icons.cancel_rounded),
  };
}
