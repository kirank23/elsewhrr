import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Opens the short links Google Maps shares ("maps.app.goo.gl/…"), which only
/// say where the pin is once they redirect. Gives every address on the way,
/// or none if it can't be read.
typedef OpenShortLink = Future<List<String>> Function(String text);

final openShortLinkProvider = Provider<OpenShortLink>((_) => MapsLink.follow);

abstract final class MapsLink {
  static final RegExp _short = RegExp(r'(?:https?://)?((?:maps\.app\.goo\.gl|goo\.gl/maps)/[\w-]+)', caseSensitive: false);

  /// The short link in [text], which may have the place's name around it.
  static Uri? shortIn(String text) {
    final m = _short.firstMatch(text);
    return m == null ? null : Uri.parse('https://${m[1]}');
  }

  /// Only Google's own addresses are ever opened.
  static bool isGoogle(Uri u) => u.scheme == 'https' && RegExp(r'^(?:[\w-]+\.)*(?:goo\.gl|google\.com|google\.co\.in)$').hasMatch(u.host);

  static Future<List<String>> follow(String text) async {
    var at = shortIn(text);
    // A browser won't show a page where a link leads.
    if (at == null || kIsWeb) return const <String>[];
    final seen = <String>[];
    final client = HttpClient()..connectionTimeout = const Duration(seconds: 6);
    try {
      for (var hop = 0; hop < 4 && at != null && isGoogle(at); hop++) {
        final request = await client.getUrl(at).timeout(const Duration(seconds: 6));
        request.followRedirects = false;
        final response = await request.close().timeout(const Duration(seconds: 6));
        final next = response.isRedirect ? response.headers.value(HttpHeaders.locationHeader) : null;
        unawaited(response.listen((_) {}, onError: (_) {}).cancel());
        at = next == null ? null : at.resolve(next);
        if (at != null) seen.add('$at');
      }
    } on Object {
      // Offline or slow: the host can still paste the numbers.
    } finally {
      client.close(force: true);
    }
    return seen;
  }
}
