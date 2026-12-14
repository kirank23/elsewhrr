import 'package:flutter/material.dart';

/// Colour tokens. Widgets never hard-code colours; they use these.
abstract final class AppColors {
  static const Color ink = Color(0xFF14171F);
  static const Color muted = Color(0xFF5B6472);
  static const Color line = Color(0xFFE6EAF0);
  static const Color background = Color(0xFFF6F8FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sun = Color(0xFFFFC83D);
  static const Color sunLight = Color(0xFFFFF1C7);
  static const Color link = Color(0xFF1F6FD1);
  static const Color skyLight = Color(0xFFE3F0FC);
  static const Color success = Color(0xFF2E7A55);
  static const Color successLight = Color(0xFFE2F2EA);
  static const Color danger = Color(0xFFA3261B);
  static const Color dangerLight = Color(0xFFF9E3E1);
  static const Color headerTop = Color(0xFFBCDCF7);
  static const Color headerBottom = Color(0xFFE7F2FC);
  static const Color glow = Color(0x66FFC83D);
  static const Color skeleton = Color(0xFFE9EDF3);
  static const Color skeletonHighlight = Color(0xFFF5F7FA);
  static const Color scrim = Color(0x8014171F);
  static const Color onInk = Color(0xFFFFFFFF);
  static const Color mutedOnInk = Color(0xFFB9C0CC);
  static const Color shadow = Color(0x0F142850); // rgba(20,40,80,0.06)
  static const Color shadowStrong = Color(0x1F142850);
  static const Color locked = Color(0xFFC9CFD8);
  static const Color mapLand = Color(0xFFEFF3F8);
  static const Color mapWater = Color(0xFFD7E8F8);
  static const Color mapExplored = Color(0xFF8CCBA8);

  // Badge tiers.
  static const Color bronze = Color(0xFFC98B4E);
  static const Color silver = Color(0xFFB8C2CC);
  static const Color gold = Color(0xFFF2B632);

  // Badge categories (fill colours).
  static const Color catMonsoon = Color(0xFF4F9BD9);
  static const Color catFood = Color(0xFFE9824A);
  static const Color catHeritage = Color(0xFFB0794A);
  static const Color catTrek = Color(0xFF3F9B6B);
  static const Color catSocial = Color(0xFFB667C9);

  /// Placeholder image gradients per category id.
  static const Map<String, List<Color>> categoryGradients = <String, List<Color>>{
    'walks': <Color>[Color(0xFFF7D9A8), Color(0xFFE59A5B)],
    'treks': <Color>[Color(0xFFB9E0C4), Color(0xFF3F8F62)],
    'food': <Color>[Color(0xFFFFD3B0), Color(0xFFD9603B)],
    'workshops': <Color>[Color(0xFFE8D5C4), Color(0xFFA0694A)],
    'camping': <Color>[Color(0xFF34406B), Color(0xFF151B33)],
    'water': <Color>[Color(0xFFBFE3F7), Color(0xFF2F7FBF)],
    'nightlife': <Color>[Color(0xFF6A4C9C), Color(0xFF241A3D)],
    'wellness': <Color>[Color(0xFFD8EBD9), Color(0xFF7FB08A)],
  };

  /// Chart series colours (admin).
  static const List<Color> chart = <Color>[link, sun, success, Color(0xFFB667C9), Color(0xFFE9824A)];
}

/// Spacing scale (4-pt).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 20;
  static const double xxl = 24;
  static const double xxxl = 32;
  static const double huge = 48;

  /// Horizontal page padding.
  static const double page = 20;

  /// Space reserved at the bottom of scrollables for the floating nav.
  static const double navClearance = 112;

  static const EdgeInsets pageInsets = EdgeInsets.symmetric(horizontal: page);
  static const EdgeInsets cardInsets = EdgeInsets.all(lg);
}

/// Corner radii.
abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double button = 20;
  static const double card = 24;
  static const double sheet = 28;
  static const double pill = 999;

  static const BorderRadius cardR = BorderRadius.all(Radius.circular(card));
  static const BorderRadius buttonR = BorderRadius.all(Radius.circular(button));
  static const BorderRadius pillR = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius smR = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdR = BorderRadius.all(Radius.circular(md));
  static const BorderRadius xsR = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius sheetR = BorderRadius.vertical(top: Radius.circular(sheet));
}

/// Shadows.
abstract final class AppShadows {
  /// `0 6 20 rgba(20,40,80,0.06)`
  static const List<BoxShadow> card = <BoxShadow>[
    BoxShadow(color: AppColors.shadow, offset: Offset(0, 6), blurRadius: 20),
  ];
  static const List<BoxShadow> raised = <BoxShadow>[
    BoxShadow(color: AppColors.shadowStrong, offset: Offset(0, 10), blurRadius: 30),
  ];
  static const List<BoxShadow> none = <BoxShadow>[];
}

/// Motion tokens.
abstract final class AppDurations {
  static const Duration tap = Duration(milliseconds: 150);
  static const Duration state = Duration(milliseconds: 250);
  static const Duration page = Duration(milliseconds: 350);
  static const Duration fade = Duration(milliseconds: 200);
  static const Duration stagger = Duration(milliseconds: 40);
  static const Duration shimmer = Duration(milliseconds: 1200);
  static const Duration minSkeleton = Duration(milliseconds: 300);
  static const Duration toast = Duration(seconds: 3);
  static const Duration progress = Duration(milliseconds: 600);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Max number of list items that get a staggered entrance.
  static const int staggerCount = 8;
}

/// Sizes that are not spacing.
abstract final class AppSizes {
  static const double buttonHeight = 52;
  static const double buttonHeightSmall = 40;
  static const double tapTarget = 44;
  static const double chipHeight = 36;
  static const double navHeight = 64;
  static const double iconSm = 16;
  static const double iconMd = 20;
  static const double iconLg = 24;
  static const double iconXl = 32;
  static const double avatarSm = 28;
  static const double avatarMd = 40;
  static const double avatarLg = 64;
  static const double avatarXl = 96;
  static const double cardImage = 168;
  static const double heroImage = 300;
  static const double otpBox = 48;
  static const double maxContentWidth = 720;
  static const double sidebarWidth = 248;
  static const double dragHandleWidth = 40;
  static const double dragHandleHeight = 4;
  static const double qr = 200;
  static const double progressHeight = 8;
}

/// Layout breakpoints (logical px).
abstract final class Breakpoints {
  static const double compact = 600;
  static const double expanded = 840;

  static bool isCompact(double width) => width < compact;
  static bool isMedium(double width) => width >= compact && width < expanded;
  static bool isExpanded(double width) => width >= expanded;
}
