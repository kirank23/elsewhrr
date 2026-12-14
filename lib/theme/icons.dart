import 'package:flutter/material.dart';

/// Maps icon keys stored in the DB (e.g. `categories.icon`) to icons.
abstract final class AppIcons {
  static const Map<String, IconData> byKey = <String, IconData>{
    'walks': Icons.directions_walk_rounded,
    'treks': Icons.terrain_rounded,
    'food': Icons.ramen_dining_rounded,
    'workshops': Icons.palette_rounded,
    'camping': Icons.cabin_rounded,
    'water': Icons.kayaking_rounded,
    'nightlife': Icons.nightlife_rounded,
    'wellness': Icons.self_improvement_rounded,
    'monsoon': Icons.water_drop_rounded,
    'heritage': Icons.account_balance_rounded,
    'trek': Icons.landscape_rounded,
    'social': Icons.groups_rounded,
    'mystery': Icons.help_center_rounded,
  };

  static IconData of(String? key) => byKey[key] ?? Icons.explore_rounded;
}
