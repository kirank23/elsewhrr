import 'package:flutter/services.dart';

/// Knows which bundled assets exist, so real photos dropped into
/// `assets/images/experiences/` are picked up automatically and missing ones
/// fall back to painted placeholders.
abstract final class AssetCatalog {
  static Set<String> _assets = <String>{};

  static Future<void> load([AssetBundle? bundle]) async {
    try {
      final manifest = await AssetManifest.loadFromAssetBundle(bundle ?? rootBundle);
      _assets = manifest.listAssets().toSet();
    } on Object {
      _assets = <String>{};
    }
  }

  static bool has(String path) => _assets.contains(path);

  /// For tests.
  static void debugSet(Set<String> assets) => _assets = assets;
}
