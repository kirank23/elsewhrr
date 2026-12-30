import 'package:flutter/material.dart';

/// Colour tokens. Widgets never hard-code colours; they use these.
abstract final class AppColors {
  static const Color ink = Color(0xFF0E1726);
  static const Color inkSoft = Color(0xFF33415A);
  static const Color muted = Color(0xFF556070);
  static const Color line = Color(0xFFD9E0EA);

  /// Edge of a control someone can tap or type in: 3.2:1 on white. [line] is
  /// only for decoration.
  static const Color outlineQuiet = Color(0xFF8391A6);
  static const Color divider = Color(0xFFEEF1F6);
  static const Color track = Color(0xFFE4E9F1);
  static const Color bg = Color(0xFFF3F6FB);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color sun = Color(0xFFFFC233);
  static const Color sunLight = Color(0xFFFFF2C9);
  static const Color sunGlow = Color(0xFFFFDF8A);
  static const Color sky = Color(0xFFA9D4FF);
  static const Color skyLight = Color(0xFFEEF6FF);
  static const Color royal = Color(0xFF2563EB);
  static const Color coral = Color(0xFFFF6B3D);
  static const Color accentRed = Color(0xFFE05260);
  static const Color green = Color(0xFF15803D);
  static const Color greenLight = Color(0xFFDCFCE7);
  static const Color greenText = Color(0xFF14532D);
  static const Color violet = Color(0xFF7C3AED);
  static const Color violetLight = Color(0xFFEDE9FE);
  static const Color violetText = Color(0xFF4C1D95);
  static const Color danger = Color(0xFFB42318);
  static const Color dangerLight = Color(0xFFFEE4E2);
  static const Color skeletonHighlight = Color(0xFFF7F9FC);

  /// Text colour for each soft tag background; ink on anything else.
  static Color onTag(Color background) => switch (background) {
    greenLight => greenText,
    violetLight => violetText,
    dangerLight => danger,
    ink || green || violet || danger || royal => onInk,
    _ => ink,
  };

  static const Color scrim = Color(0x800E1726);
  static const Color onInk = Color(0xFFFFFFFF);
  static const Color mutedOnInk = Color(0xFFC9D3E3);
  static const Color shadow = Color(0x0F0E1726); // ink at 6%
  static const Color shadowStrong = Color(0x290E1726); // ink at 16%
  static const Color locked = Color(0xFFC9CFD8);
  static const Color mapLand = Color(0xFFEFF3F8);
  static const Color mapWater = Color(0xFFD7E8F8);
  static const Color mapExplored = Color(0xFF8CCBA8);
  static const Color mapWave = Color(0xFFBFD9F1);
  static const Color mapWaterText = Color(0xFF5B83AB);
  static const Color mapSoon = Color(0xFFE9EDF3);
  static const Color mapHatch = Color(0xFFCDD5E0);

  // Mystery Saturday's sky, from ink.
  static const Color night = Color(0xFF16295C);
  static const Color nightGlow = Color(0xFF2B5AA8);

  // Passport quests.
  static const Color mint = Color(0xFF9BE0B0);
  static const Color mintLight = Color(0xFFEFFBF3);
  static const Color lilac = Color(0xFFC9B8FF);
  static const Color bronzeLight = Color(0xFFF3C9A6);

  // Stamp tiers.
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
  static const List<Color> chart = <Color>[royal, sun, green, violet, coral];
}

/// Spacing scale (4-pt).
abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 40;
  static const double huge = 48;

  /// Horizontal page padding.
  static const double page = 18;

  /// Space reserved at the bottom of scrollables for the floating nav.
  static const double navClearance = 104;

  static const EdgeInsets pageInsets = EdgeInsets.symmetric(horizontal: page);
  static const EdgeInsets cardInsets = EdgeInsets.all(lg);
}

/// Corner radii.
abstract final class AppRadii {
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double card = 22;
  static const double group = 20;
  static const double panel = 18;
  static const double sticker = 10;
  static const double sheet = 26;
  static const double pill = 999;

  static const BorderRadius cardR = BorderRadius.all(Radius.circular(card));
  static const BorderRadius groupR = BorderRadius.all(Radius.circular(group));
  static const BorderRadius panelR = BorderRadius.all(Radius.circular(panel));
  static const BorderRadius stickerR = BorderRadius.all(Radius.circular(sticker));
  static const BorderRadius pillR = BorderRadius.all(Radius.circular(pill));
  static const BorderRadius smR = BorderRadius.all(Radius.circular(sm));
  static const BorderRadius mdR = BorderRadius.all(Radius.circular(md));
  static const BorderRadius xsR = BorderRadius.all(Radius.circular(xs));
  static const BorderRadius sheetR = BorderRadius.vertical(top: Radius.circular(sheet));
}

/// Shadows.
abstract final class AppShadows {
  /// Quiet cards: `0 6 20` ink at 6%.
  static const List<BoxShadow> card = <BoxShadow>[BoxShadow(color: AppColors.shadow, offset: Offset(0, 6), blurRadius: 20)];
  static const List<BoxShadow> raised = <BoxShadow>[BoxShadow(color: AppColors.shadowStrong, offset: Offset(0, 10), blurRadius: 30)];

  /// Hard "pop" shadow: solid ink, no blur. Never combine with [card].
  static List<BoxShadow> hard(double offset) => <BoxShadow>[BoxShadow(color: AppColors.ink, offset: Offset(0, offset))];
  static const List<BoxShadow> pop = <BoxShadow>[BoxShadow(color: AppColors.ink, offset: Offset(0, 3))];
  static const List<BoxShadow> popLarge = <BoxShadow>[BoxShadow(color: AppColors.ink, offset: Offset(0, 4))];
  static const List<BoxShadow> popSmall = <BoxShadow>[BoxShadow(color: AppColors.ink, offset: Offset(0, 2))];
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
  static const Duration camera = Duration(milliseconds: 450);
  static const Duration progress = Duration(milliseconds: 600);
  static const Curve enter = Curves.easeOutCubic;
  static const Curve exit = Curves.easeInCubic;

  /// Max number of list items that get a staggered entrance.
  static const int staggerCount = 8;
}

/// Sizes that are not spacing.
abstract final class AppSizes {
  /// Every filled and outlined button.
  static const double buttonHeight = 40;

  /// The one main action on a screen.
  static const double buttonTall = 50;

  /// Ink outline width on pop elements and line width on quiet inputs.
  static const double outline = 2;
  static const double tapTarget = 44;
  static const double chipHeight = 36;
  static const double navHeight = 62;

  /// Least space under the floating nav.
  static const double navGap = 22;
  static const double iconSm = 15;
  static const double iconMd = 18;
  static const double iconLg = 22;

  /// An emoji icon with no size of its own.
  static const double emoji = 20;

  /// The tile behind an icon in a list of facts.
  static const double factTile = 40;
  static const double iconXl = 28;
  static const double avatarSm = 26;
  static const double avatarMd = 36;
  static const double avatarLg = 58;
  static const double avatarXl = 88;
  static const double cardImage = 256;
  static const double heroImage = 386;
  static const double otpBox = 44;
  static const double maxContentWidth = 720;
  static const double sidebarWidth = 248;
  static const double dragHandleWidth = 40;
  static const double dragHandleHeight = 4;
  static const double qr = 200;
  static const double progressHeight = 12;
}

/// Tilt angles in degrees. Purely visual: never tilt body text or inputs.
abstract final class AppTilt {
  static const double highlight = -2;
  static const double sticker = -3;
  static const double stickerAlt = 3;
  static const double tile = 5;

  static double radians(double degrees) => degrees * 3.1415926535897932 / 180;
}

/// Layout breakpoints (logical px).
abstract final class Breakpoints {
  static const double compact = 600;

  /// From here the Passport puts its sheet beside the map.
  static const double sidePanel = 700;
  static const double expanded = 840;

  static bool isCompact(double width) => width < compact;
  static bool isMedium(double width) => width >= compact && width < expanded;
  static bool isExpanded(double width) => width >= expanded;
}

/// The colour tokens as a [ThemeExtension], for code that reads them from the
/// theme. [AppColors] holds the same values as constants for `const` widgets.
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    this.ink = AppColors.ink,
    this.inkSoft = AppColors.inkSoft,
    this.muted = AppColors.muted,
    this.line = AppColors.line,
    this.bg = AppColors.bg,
    this.surface = AppColors.surface,
    this.sun = AppColors.sun,
    this.sky = AppColors.sky,
    this.royal = AppColors.royal,
    this.coral = AppColors.coral,
    this.green = AppColors.green,
    this.violet = AppColors.violet,
    this.danger = AppColors.danger,
  });

  final Color ink;
  final Color inkSoft;
  final Color muted;
  final Color line;
  final Color bg;
  final Color surface;
  final Color sun;
  final Color sky;
  final Color royal;
  final Color coral;
  final Color green;
  final Color violet;
  final Color danger;

  static AppTokens of(BuildContext context) => Theme.of(context).extension<AppTokens>() ?? const AppTokens();

  @override
  AppTokens copyWith({
    Color? ink,
    Color? inkSoft,
    Color? muted,
    Color? line,
    Color? bg,
    Color? surface,
    Color? sun,
    Color? sky,
    Color? royal,
    Color? coral,
    Color? green,
    Color? violet,
    Color? danger,
  }) => AppTokens(
    ink: ink ?? this.ink,
    inkSoft: inkSoft ?? this.inkSoft,
    muted: muted ?? this.muted,
    line: line ?? this.line,
    bg: bg ?? this.bg,
    surface: surface ?? this.surface,
    sun: sun ?? this.sun,
    sky: sky ?? this.sky,
    royal: royal ?? this.royal,
    coral: coral ?? this.coral,
    green: green ?? this.green,
    violet: violet ?? this.violet,
    danger: danger ?? this.danger,
  );

  @override
  AppTokens lerp(AppTokens? other, double t) => other == null || t < 0.5 ? this : other;
}
