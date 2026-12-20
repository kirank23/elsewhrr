import 'package:flutter/material.dart';

/// What a host can tick under "Good for". Stored as tags on the listing, and
/// offered as filters once a listing in the city has them.
abstract final class ListingTags {
  static const List<String> goodFor = <String>['women-only batches', 'kid friendly', 'wheelchair friendly'];

  static IconData icon(String tag) => switch (tag) {
    'women-only batches' => Icons.woman_rounded,
    'kid friendly' => Icons.family_restroom_rounded,
    _ => Icons.accessible_rounded,
  };
}
