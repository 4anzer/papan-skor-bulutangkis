import 'package:material_ui/material_ui.dart';

abstract final class AppTheme {
  static final dark = ThemeData(
    colorScheme: const ColorScheme.dark(
      primary: Color(0xFFE7F2EC),
      onPrimary: Color(0xFF121816),
      primaryContainer: Color(0xFF1C2620),
      onPrimaryContainer: Color(0xFFF2F5F3),
      secondaryContainer: Color(0xFF1C2620),
      onSecondaryContainer: Color(0xFFF2F5F3),
      surface: Color(0xFF141C18),
      onSurface: Color(0xFFF2F5F3),
      onSurfaceVariant: Color(0xFFA9BBB3),
      error: Color(0xFFFF8A78),
      onError: Color(0xFF2B0B06),
      surfaceTint: Colors.transparent,
    ),
    scaffoldBackgroundColor: const Color(0xFF0C1210),
  );
}
