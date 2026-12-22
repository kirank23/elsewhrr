import 'package:flutter/material.dart';

/// Emoji-style audience markers for the discovery filters.
class AudienceArt extends StatelessWidget {
  const AudienceArt(this.name, {super.key, this.size = 28});

  final String name;
  final double size;

  String get _emoji => switch (name) {
    'kids' => '🧒',
    'big_groups' => '👥',
    'couples' => '👫',
    _ => '✨',
  };

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox.square(
      dimension: size,
      child: Center(
        child: Text(
          _emoji,
          style: TextStyle(fontSize: size * 0.78, height: 1),
          textAlign: TextAlign.center,
        ),
      ),
    ),
  );
}
