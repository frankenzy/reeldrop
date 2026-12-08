import 'package:flutter/material.dart';

abstract final class AppColors {
  static const background = Color(0xFFEDEDF1);
  static const surface = Color(0xFFFFFFFF);
  static const surfaceMuted = Color(0xFFE3E3E9);
  static const primary = Color(0xFF6A3FF0);
  static const primaryLight = Color(0xFF9C7CFF);
  static const text = Color(0xFF111114);
  // Plus foncé que sur la maquette, pour rester lisible sur le fond gris.
  static const textSecondary = Color(0xFF5E5E6A);
  static const error = Color(0xFFC62828);
}
