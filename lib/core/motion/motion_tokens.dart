import 'package:flutter/animation.dart';

abstract final class MotionTokens {
  static const Duration press = Duration(milliseconds: 90);
  static const Duration quick = Duration(milliseconds: 160);
  static const Duration base = Duration(milliseconds: 240);
  static const Duration slow = Duration(milliseconds: 400);
  static const Duration map = Duration(milliseconds: 520);
  static const Duration hero = Duration(milliseconds: 700);
  static const Duration reduced = Duration(milliseconds: 120);

  static const Curve snap = Cubic(0.2, 1.4, 0.4, 1);
  static const Curve settle = Curves.easeOutCubic;
  static const Curve linear = Curves.linear;

  static const double stickerMass = 1;
  static const double stickerStiffness = 520;
  static const double stickerDamping = 26;
}
