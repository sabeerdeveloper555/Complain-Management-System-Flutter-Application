import 'package:flutter/material.dart';

/// Central palette for the app. Deliberately avoids blue/purple hues in
/// favor of a civic green + amber identity.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF1B7A43);
  static const Color primaryDark = Color(0xFF0F5C30);
  static const Color secondary = Color(0xFFF57C00);
  static const Color surfaceTint = Color(0xFFF3F7F3);

  static const Color statusPending = Color(0xFF757575);
  static const Color statusInProgress = Color(0xFFF57C00);
  static const Color statusResolved = Color(0xFF1B7A43);
}
