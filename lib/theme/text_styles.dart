import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'tokens.dart';

/// Typography tokens: Bricolage Grotesque for headings and amounts, DM Sans
/// for everything else. Both are bundled.
abstract final class AppText {
  static const String headingFamily = 'BricolageGrotesque';
  static const String family = 'DMSans';

  /// Bundled fonts for scripts the brand fonts lack, so web never fetches
  /// fallback fonts. Native platforms have their own colour emoji.
  static const List<String> fallback = <String>[
    'NotoSansDevanagari',
    'NotoSansTamil',
    'NotoSansTelugu',
    'NotoSansKannada',
    'NotoSansBengali',
    if (kIsWeb) 'NotoColorEmoji',
  ];

  /// Celebrations and the huge level number.
  static const TextStyle hero = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 58,
    height: 0.95,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -1.16,
  );

  /// Big amounts and hero headlines.
  static const TextStyle display = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 44,
    height: 1,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.88,
  );

  /// Screen title.
  static const TextStyle h1 = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 26,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.63,
  );

  /// Card title.
  static const TextStyle h2 = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 18,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.43,
  );

  /// Section title.
  static const TextStyle h3 = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 18,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.36,
  );

  /// Title on a photo card.
  static const TextStyle cardTitle = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 1.15,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.32,
  );
  static const TextStyle title = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const TextStyle body = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );
  static const TextStyle bodyStrong = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.4,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );
  static const TextStyle bodyMuted = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.5,
    fontWeight: FontWeight.w400,
    color: AppColors.inkSoft,
  );
  static const TextStyle small = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.ink,
  );
  static const TextStyle smallMuted = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
  );
  static const TextStyle caption = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
  );

  /// Kicker. Always uppercase.
  static const TextStyle overline = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 11,
    height: 1.3,
    fontWeight: FontWeight.w800,
    color: AppColors.inkSoft,
    letterSpacing: 1.32,
  );

  /// Sticker label. Always uppercase.
  static const TextStyle sticker = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 10,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: 0.60,
  );
  static const TextStyle button = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );
  static const TextStyle chip = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w600,
    color: AppColors.ink,
  );
  static const TextStyle price = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 14,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.16,
  );
  static const TextStyle priceStrike = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 12,
    height: 1.3,
    fontWeight: FontWeight.w500,
    color: AppColors.muted,
    decoration: TextDecoration.lineThrough,
    decorationColor: AppColors.muted,
  );
  static const TextStyle link = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.3,
    fontWeight: FontWeight.w700,
    color: AppColors.royal,
  );
  static const TextStyle stat = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 24,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.48,
  );
  static const TextStyle navLabel = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.onInk,
  );

  // The refined scale: 12 tags, 13 facts, 15 body, 16 card title, 20 section,
  // 28 page title. Home, Experience and Checkout use it first.

  /// Page title.
  static const TextStyle pageTitle = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 28,
    height: 1.1,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.67,
  );

  /// Section heading.
  static const TextStyle section = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 20,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.4,
  );

  /// Title on an experience ticket.
  static const TextStyle ticketTitle = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.3,
  );

  /// Body copy meant for reading.
  static const TextStyle lead = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 1.45,
    fontWeight: FontWeight.w400,
    color: AppColors.ink,
  );

  /// A value worth finding at a glance.
  static const TextStyle leadStrong = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 15,
    height: 1.35,
    fontWeight: FontWeight.w700,
    color: AppColors.ink,
  );

  /// Facts: area, duration, labels.
  static const TextStyle fact = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 13,
    height: 1.4,
    fontWeight: FontWeight.w500,
    color: AppColors.inkSoft,
  );

  /// Label on a tall button.
  static const TextStyle buttonTall = TextStyle(
    fontFamily: family,
    fontFamilyFallback: fallback,
    fontSize: 16,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
  );

  /// Price on a ticket.
  static const TextStyle priceCard = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 17,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.3,
  );

  /// The amount someone is about to pay.
  static const TextStyle priceTotal = TextStyle(
    fontFamily: headingFamily,
    fontFamilyFallback: fallback,
    fontSize: 22,
    height: 1.2,
    fontWeight: FontWeight.w800,
    color: AppColors.ink,
    letterSpacing: -0.44,
  );
}
