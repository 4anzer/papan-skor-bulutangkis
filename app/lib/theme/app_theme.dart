import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../badminton_core.dart';

abstract final class AppTheme {
  static final dark = _build(
    brightness: Brightness.dark,
    background: const Color(0xFF0C1210),
    scheme: const ColorScheme.dark(
      primary: Color(0xFFE7F2EC),
      onPrimary: Color(0xFF121816),
      secondary: Color(0xFFA9BBB3),
      tertiary: Color(0xFFA9BBB3),
      surface: Color(0xFF141C18),
      surfaceContainerHigh: Color(0xFF1E2923),
      surfaceContainer: Color(0xFF1C2620),
      onSurface: Color(0xFFF2F5F3),
      onSurfaceVariant: Color(0xFFA9BBB3),
      outline: Color(0xFF314039),
      error: Color(0xFFFF8A78),
      onError: Color(0xFF2B0B06),
      surfaceTint: Colors.transparent,
      scrim: Color(0x9E000000),
    ),
    scoreColors: const ScoreColors(
      sideA: SideColors(
        accent: Color(0xFFF0B429),
        ink: Color(0xFF1A1406),
        wash: Color(0xFF2A2B1A),
        banner: Color(0xFF3A2E10),
      ),
      sideB: SideColors(
        accent: Color(0xFF3EC6E0),
        ink: Color(0xFF041418),
        wash: Color(0xFF182D2C),
        banner: Color(0xFF0E3038),
      ),
      live: Color(0xFF3DDC97),
      dim: Color(0xFF7E948A),
    ),
  );

  static final light = _build(
    brightness: Brightness.light,
    background: const Color(0xFFF4F6F3),
    scheme: const ColorScheme.light(
      primary: Color(0xFF121816),
      onPrimary: Color(0xFFF2F5F3),
      secondary: Color(0xFF54665E),
      tertiary: Color(0xFF54665E),
      surface: Color(0xFFFFFFFF),
      surfaceContainerHigh: Color(0xFFFFFFFF),
      surfaceContainer: Color(0xFFE7EEEA),
      onSurface: Color(0xFF121816),
      onSurfaceVariant: Color(0xFF54665E),
      outline: Color(0xFFD5DED8),
      error: Color(0xFF9A3412),
      onError: Color(0xFFFFFFFF),
      surfaceTint: Colors.transparent,
      scrim: Color(0x66121816),
    ),
    scoreColors: const ScoreColors(
      sideA: SideColors(
        accent: Color(0xFF8A5A00),
        ink: Color(0xFFFFF8E8),
        wash: Color(0xFFFBF3DE),
        banner: Color(0xFFFBF3DE),
      ),
      sideB: SideColors(
        accent: Color(0xFF0C6E82),
        ink: Color(0xFFF3FCFE),
        wash: Color(0xFFE6F5F8),
        banner: Color(0xFFE6F5F8),
      ),
      live: Color(0xFF067647),
      dim: Color(0xFF54665E),
    ),
  );

  static const scoreStyle = TextStyle(
    fontFamily: 'BarlowCondensed',
    fontWeight: FontWeight.w700,
    fontFeatures: [FontFeature.tabularFigures()],
    fontSize: 40,
    height: 0.9,
  );

  static ThemeData _build({
    required Brightness brightness,
    required Color background,
    required ColorScheme scheme,
    required ScoreColors scoreColors,
  }) {
    const shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.all(Radius.circular(12)),
    );
    final border = OutlineInputBorder(
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      borderSide: BorderSide(color: scheme.outline),
    );
    const type = TextTheme(
      headlineMedium: TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.3,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      bodyLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      bodyMedium: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        height: 1.35,
      ),
      bodySmall: TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      labelLarge: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
      labelMedium: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.2,
      ),
    );
    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: scheme,
      scaffoldBackgroundColor: background,
      fontFamily: 'Manrope',
      textTheme: type,
      extensions: [scoreColors],
      appBarTheme: AppBarTheme(
        backgroundColor: background,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: type.headlineMedium?.copyWith(
          color: scheme.onSurface,
          fontFamily: 'Manrope',
        ),
        systemOverlayStyle: brightness == Brightness.dark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        indicatorColor: Colors.transparent,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final selected = states.contains(WidgetState.selected);
          return type.labelMedium?.copyWith(
            color: selected ? scheme.primary : scoreColors.dim,
            fontFamily: 'Manrope',
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          return IconThemeData(
            color: states.contains(WidgetState.selected)
                ? scheme.primary
                : scoreColors.dim,
          );
        }),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
          side: BorderSide(color: scheme.outline),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(48, 48),
          shape: shape,
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 12,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.primary, width: 1.5),
        ),
        errorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error),
        ),
        focusedErrorBorder: border.copyWith(
          borderSide: BorderSide(color: scheme.error, width: 1.5),
        ),
        errorStyle: type.bodySmall?.copyWith(color: scheme.error),
        hintStyle: type.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
      ),
      cardTheme: CardThemeData(
        margin: EdgeInsets.zero,
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: shape.copyWith(side: BorderSide(color: scheme.outline)),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        barrierColor: scheme.scrim,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
        ),
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class SideColors {
  const SideColors({
    required this.accent,
    required this.ink,
    required this.wash,
    required this.banner,
  });

  final Color accent;
  final Color ink;
  final Color wash;
  final Color banner;

  SideColors lerp(SideColors other, double t) => SideColors(
    accent: Color.lerp(accent, other.accent, t)!,
    ink: Color.lerp(ink, other.ink, t)!,
    wash: Color.lerp(wash, other.wash, t)!,
    banner: Color.lerp(banner, other.banner, t)!,
  );
}

class ScoreColors extends ThemeExtension<ScoreColors> {
  const ScoreColors({
    required this.sideA,
    required this.sideB,
    required this.live,
    required this.dim,
  });

  final SideColors sideA;
  final SideColors sideB;
  final Color live;
  final Color dim;

  static ScoreColors of(BuildContext context) =>
      Theme.of(context).extension<ScoreColors>()!;

  SideColors forSide(Side side) => side == Side.a ? sideA : sideB;

  @override
  ScoreColors copyWith({
    SideColors? sideA,
    SideColors? sideB,
    Color? live,
    Color? dim,
  }) => ScoreColors(
    sideA: sideA ?? this.sideA,
    sideB: sideB ?? this.sideB,
    live: live ?? this.live,
    dim: dim ?? this.dim,
  );

  @override
  ScoreColors lerp(ScoreColors? other, double t) {
    if (other == null) return this;
    return ScoreColors(
      sideA: sideA.lerp(other.sideA, t),
      sideB: sideB.lerp(other.sideB, t),
      live: Color.lerp(live, other.live, t)!,
      dim: Color.lerp(dim, other.dim, t)!,
    );
  }
}
