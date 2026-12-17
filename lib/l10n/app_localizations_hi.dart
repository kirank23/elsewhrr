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
  String get searchHint => 'ट्रेक, फ़ूड वॉक, जगहें…';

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

  @override
  String get profileTitle => 'प्रोफ़ाइल';

  @override
  String get editProfile => 'प्रोफ़ाइल बदलें';

  @override
  String get accountSettings => 'खाता सेटिंग';

  @override
  String get paymentMethods => 'भुगतान के तरीके';

  @override
  String get paymentsAndInvoices => 'भुगतान और इनवॉइस';

  @override
  String get credits => 'क्रेडिट';

  @override
  String get promoCodes => 'प्रोमो कोड';

  @override
  String get myReviews => 'मेरी समीक्षाएँ';

  @override
  String get wishlist => 'विशलिस्ट';

  @override
  String get friends => 'दोस्त';

  @override
  String get inviteFriends => 'दोस्तों को बुलाएँ';

  @override
  String get squad => 'स्क्वाड और लीडरबोर्ड';

  @override
  String get messages => 'संदेश';

  @override
  String get helpCenter => 'सहायता केंद्र';

  @override
  String get termsAndPolicies => 'नियम और नीतियाँ';

  @override
  String get dataAndPrivacy => 'डेटा और गोपनीयता';

  @override
  String get currency => 'मुद्रा';

  @override
  String get deleteAccount => 'खाता हटाएँ';

  @override
  String get emergencyContacts => 'आपातकालीन संपर्क';

  @override
  String get notificationSettings => 'सूचना सेटिंग';

  @override
  String get hostingMode => 'होस्टिंग मोड';

  @override
  String get becomeAHost => 'होस्ट बनें';

  @override
  String get sectionAccount => 'खाता';

  @override
  String get sectionMoney => 'पैसे';

  @override
  String get sectionSocial => 'दोस्त और समुदाय';

  @override
  String get sectionSupport => 'मदद और कानूनी';

  @override
  String get sectionHosting => 'होस्टिंग';

  @override
  String get save => 'सहेजें';

  @override
  String appVersion(String version) {
    return 'संस्करण $version';
  }

  @override
  String get languageNote => 'और भारतीय भाषाएँ जल्द आ रही हैं।';

  @override
  String get comingSoon => 'जल्द आ रहा है';
}
