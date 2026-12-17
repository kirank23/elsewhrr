// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Elsewhrr';

  @override
  String get tabExplore => 'Explore';

  @override
  String get tabPlan => 'Plan';

  @override
  String get tabPassport => 'Passport';

  @override
  String get tabTrips => 'Trips';

  @override
  String get tabToday => 'Today';

  @override
  String get tabListings => 'Listings';

  @override
  String get tabEarnings => 'Earnings';

  @override
  String get tabProfile => 'Profile';

  @override
  String get welcomeTitle => 'Offbeat local experiences, hosted by locals';

  @override
  String get welcomeSubtitle =>
      'Sunrise walks, monsoon treks, home kitchens and hidden lanes across India.';

  @override
  String get getStarted => 'Get started';

  @override
  String get continueWithWhatsapp => 'Continue with WhatsApp';

  @override
  String get continueWithSms => 'Send code by SMS';

  @override
  String get phoneLabel => 'Mobile number';

  @override
  String get otpTitle => 'Enter the 6-digit code';

  @override
  String otpSentTo(String phone) {
    return 'Sent to $phone';
  }

  @override
  String get verify => 'Verify';

  @override
  String resendIn(int seconds) {
    return 'Resend in $seconds s';
  }

  @override
  String get resend => 'Resend code';

  @override
  String get searchHint => 'Treks, food walks, places…';

  @override
  String get thisWeekend => 'This weekend';

  @override
  String get lastMinuteDeals => 'Last-minute deals';

  @override
  String get joinAGroup => 'Join a group';

  @override
  String get bookNow => 'Book now';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count seats left',
      one: '1 seat left',
    );
    return '$_temp0';
  }

  @override
  String get tryAgain => 'Try again';

  @override
  String get youAreOffline => 'You’re offline. Showing saved data.';

  @override
  String get somethingWentWrong => 'Something went wrong';

  @override
  String get language => 'Language';

  @override
  String get logOut => 'Log out';

  @override
  String get help => 'Help';

  @override
  String get notifications => 'Notifications';

  @override
  String get profileTitle => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get accountSettings => 'Account settings';

  @override
  String get paymentMethods => 'Payment methods';

  @override
  String get paymentsAndInvoices => 'Payments and invoices';

  @override
  String get credits => 'Credits';

  @override
  String get promoCodes => 'Promo codes';

  @override
  String get myReviews => 'My reviews';

  @override
  String get wishlist => 'Wishlist';

  @override
  String get friends => 'Friends';

  @override
  String get inviteFriends => 'Invite friends';

  @override
  String get squad => 'Squad and leaderboard';

  @override
  String get messages => 'Messages';

  @override
  String get helpCenter => 'Help center';

  @override
  String get termsAndPolicies => 'Terms and policies';

  @override
  String get dataAndPrivacy => 'Data and privacy';

  @override
  String get currency => 'Currency';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get emergencyContacts => 'Emergency contacts';

  @override
  String get notificationSettings => 'Notification settings';

  @override
  String get hostingMode => 'Hosting mode';

  @override
  String get becomeAHost => 'Become a host';

  @override
  String get sectionAccount => 'Account';

  @override
  String get sectionMoney => 'Money';

  @override
  String get sectionSocial => 'Friends and community';

  @override
  String get sectionSupport => 'Help and legal';

  @override
  String get sectionHosting => 'Hosting';

  @override
  String get save => 'Save';

  @override
  String appVersion(String version) {
    return 'Version $version';
  }

  @override
  String get languageNote => 'More Indian languages are on the way.';

  @override
  String get comingSoon => 'Coming soon';
}
