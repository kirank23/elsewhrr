// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Hindi (`hi`).
class AppLocalizationsHi extends AppLocalizations {
  AppLocalizationsHi([String locale = 'hi']) : super(locale);

  @override
  String get appName => 'वांडरचर';

  @override
  String get tabExplore => 'खोजें';

  @override
  String get tabPlan => 'योजना';

  @override
  String get tabPassport => 'पासपोर्ट';

  @override
  String get tabTrips => 'यात्राएँ';

  @override
  String get tabToday => 'आज';

  @override
  String get tabListings => 'लिस्टिंग';

  @override
  String get tabEarnings => 'कमाई';

  @override
  String get tabProfile => 'प्रोफ़ाइल';

  @override
  String get welcomeTitle => 'स्थानीय लोगों के साथ अनोखे अनुभव';

  @override
  String get welcomeSubtitle =>
      'सूर्योदय की सैर, मानसून ट्रेक, घर का खाना और भारत की छिपी गलियाँ।';

  @override
  String get getStarted => 'शुरू करें';

  @override
  String get continueWithWhatsapp => 'WhatsApp से जारी रखें';

  @override
  String get continueWithSms => 'SMS से कोड भेजें';

  @override
  String get phoneLabel => 'मोबाइल नंबर';

  @override
  String get otpTitle => '6 अंकों का कोड डालें';

  @override
  String otpSentTo(String phone) {
    return '$phone पर भेजा गया';
  }

  @override
  String get verify => 'सत्यापित करें';

  @override
  String resendIn(int seconds) {
    return '$seconds सेकंड में दोबारा भेजें';
  }

  @override
  String get resend => 'कोड दोबारा भेजें';

  @override
  String get searchHint => 'अनुभव खोजें';

  @override
  String get thisWeekend => 'इस सप्ताहांत';

  @override
  String get lastMinuteDeals => 'आख़िरी मिनट के ऑफ़र';

  @override
  String get joinAGroup => 'ग्रुप में शामिल हों';

  @override
  String get bookNow => 'अभी बुक करें';

  @override
  String seatsLeft(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count सीटें बची हैं',
      one: '1 सीट बची है',
    );
    return '$_temp0';
  }

  @override
  String get tryAgain => 'फिर से कोशिश करें';

  @override
  String get youAreOffline => 'आप ऑफ़लाइन हैं। सहेजा गया डेटा दिख रहा है।';

  @override
  String get somethingWentWrong => 'कुछ गलत हो गया';

  @override
  String get language => 'भाषा';

  @override
  String get logOut => 'लॉग आउट';

  @override
  String get help => 'मदद';

  @override
  String get notifications => 'सूचनाएँ';
}
