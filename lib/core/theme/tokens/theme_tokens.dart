import 'package:flutter/material.dart';

class ColorTokens {
  final Color primary;
  final Color onPrimary;
  final Color primaryContainer;
  final Color onPrimaryContainer;
  final Color secondary;
  final Color onSecondary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color tertiary;
  final Color onTertiary;
  final Color background;
  final Color onBackground;
  final Color surface;
  final Color onSurface;
  final Color surfaceVariant;
  final Color onSurfaceVariant;
  final Color inverseSurface;
  final Color inversePrimary;
  final Color surfaceTint;
  final Color outline;
  final Color outlineVariant;
  final Color shadow;
  final Color error;
  final Color onError;
  final Color success;
  final Color warning;
  final Color info;
  final Color emergency;
  final Color darkSurface;
  final Color onDarkSurface;
  final Color darkBackground;
  final Color onDarkBackground;
  final Color gradientStart;
  final Color gradientEnd;

  const ColorTokens({
    required this.primary,
    required this.onPrimary,
    required this.primaryContainer,
    required this.onPrimaryContainer,
    required this.secondary,
    required this.onSecondary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.tertiary,
    required this.onTertiary,
    required this.background,
    required this.onBackground,
    required this.surface,
    required this.onSurface,
    required this.surfaceVariant,
    required this.onSurfaceVariant,
    required this.inverseSurface,
    required this.inversePrimary,
    required this.surfaceTint,
    required this.outline,
    required this.outlineVariant,
    required this.shadow,
    required this.error,
    required this.onError,
    required this.success,
    required this.warning,
    required this.info,
    required this.emergency,
    required this.darkSurface,
    required this.onDarkSurface,
    required this.darkBackground,
    required this.onDarkBackground,
    required this.gradientStart,
    required this.gradientEnd,
  });
}

class SpacingTokens {
  final double xSmall;
  final double small;
  final double medium;
  final double large;
  final double xLarge;
  final double xxLarge;

  const SpacingTokens({
    required this.xSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.xLarge,
    required this.xxLarge,
  });
}

class ShapeTokens {
  final double extraSmall;
  final double small;
  final double medium;
  final double large;
  final double extraLarge;

  const ShapeTokens({
    required this.extraSmall,
    required this.small,
    required this.medium,
    required this.large,
    required this.extraLarge,
  });
}

class TypographyTokens {
  final TextStyle headlineLarge;
  final TextStyle headlineMedium;
  final TextStyle headlineSmall;
  final TextStyle titleLarge;
  final TextStyle titleMedium;
  final TextStyle titleSmall;
  final TextStyle bodyLarge;
  final TextStyle bodyMedium;
  final TextStyle bodySmall;
  final TextStyle labelLarge;
  final TextStyle labelMedium;
  final TextStyle labelSmall;

  const TypographyTokens({
    required this.headlineLarge,
    required this.headlineMedium,
    required this.headlineSmall,
    required this.titleLarge,
    required this.titleMedium,
    required this.titleSmall,
    required this.bodyLarge,
    required this.bodyMedium,
    required this.bodySmall,
    required this.labelLarge,
    required this.labelMedium,
    required this.labelSmall,
  });
}

class ThemeTokens {
  final String id;
  final String displayName;
  final ColorTokens colors;
  final SpacingTokens spacing;
  final ShapeTokens shapes;
  final TypographyTokens typography;

  const ThemeTokens({
    required this.id,
    required this.displayName,
    required this.colors,
    required this.spacing,
    required this.shapes,
    required this.typography,
  });

  ThemeTokens copyWith({
    ColorTokens? colors,
    SpacingTokens? spacing,
    ShapeTokens? shapes,
    TypographyTokens? typography,
  }) {
    return ThemeTokens(
      id: id,
      displayName: displayName,
      colors: colors ?? this.colors,
      spacing: spacing ?? this.spacing,
      shapes: shapes ?? this.shapes,
      typography: typography ?? this.typography,
    );
  }
}

const SpacingTokens gerayeSpacingTokens = SpacingTokens(
  xSmall: 4,
  small: 8,
  medium: 16,
  large: 24,
  xLarge: 32,
  xxLarge: 48,
);

const ShapeTokens gerayeShapeTokens = ShapeTokens(
  extraSmall: 4,
  small: 8,
  medium: 12,
  large: 16,
  extraLarge: 24,
);

const TypographyTokens gerayeTypographyTokens = TypographyTokens(
  headlineLarge: TextStyle(fontSize: 32, fontWeight: FontWeight.w700, letterSpacing: -0.5),
  headlineMedium: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.25),
  headlineSmall: TextStyle(fontSize: 24, fontWeight: FontWeight.w600),
  titleLarge: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
  titleMedium: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
  titleSmall: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
  bodyLarge: TextStyle(fontSize: 16, fontWeight: FontWeight.w400, height: 1.5),
  bodyMedium: TextStyle(fontSize: 14, fontWeight: FontWeight.w400, height: 1.45),
  bodySmall: TextStyle(fontSize: 12, fontWeight: FontWeight.w400, height: 1.4),
  labelLarge: TextStyle(fontSize: 14, fontWeight: FontWeight.w500, letterSpacing: 0.1),
  labelMedium: TextStyle(fontSize: 12, fontWeight: FontWeight.w500, letterSpacing: 0.4),
  labelSmall: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, letterSpacing: 0.5),
);

const ThemeTokens gerayeThemeTokens = ThemeTokens(
  id: 'geraye',
  displayName: 'Geraye Healthcare',
  colors: ColorTokens(
    primary: Color(0xFF2E7D32),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFA5D6A7),
    onPrimaryContainer: Color(0xFF003314),
    secondary: Color(0xFF1976D2),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFBBDEFB),
    onSecondaryContainer: Color(0xFF0B2E5F),
    tertiary: Color(0xFF26A69A),
    onTertiary: Colors.white,
    background: Color(0xFFF4F6F6),
    onBackground: Color(0xFF1A1C1A),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1A1C1A),
    surfaceVariant: Color(0xFFF1F5F4),
    onSurfaceVariant: Color(0xFF494D4B),
    inverseSurface: Color(0xFF2F312F),
    inversePrimary: Color(0xFF63C27D),
    surfaceTint: Color(0xFF2E7D32),
    outline: Color(0xFFA2AAA7),
    outlineVariant: Color(0xFFD3D9D6),
    shadow: Color(0x1A000000),
    error: Color(0xFFD32F2F),
    onError: Colors.white,
    success: Color(0xFF2E7D32),
    warning: Color(0xFFF57C00),
    info: Color(0xFF0288D1),
    emergency: Color(0xFFD32F2F),
    darkSurface: Color(0xFF111412),
    onDarkSurface: Color(0xFFE0E3E1),
    darkBackground: Color(0xFF0B0F0E),
    onDarkBackground: Color(0xFFE0E3E1),
    gradientStart: Color(0xFF2E7D32),
    gradientEnd: Color(0xFF1976D2),
  ),
  spacing: gerayeSpacingTokens,
  shapes: gerayeShapeTokens,
  typography: gerayeTypographyTokens,
);

const ThemeTokens partnerClinicThemeTokens = ThemeTokens(
  id: 'partner_clinic',
  displayName: 'Partner Clinic',
  colors: ColorTokens(
    primary: Color(0xFF6A1B9A),
    onPrimary: Colors.white,
    primaryContainer: Color(0xFFD1C4E9),
    onPrimaryContainer: Color(0xFF32004F),
    secondary: Color(0xFF00897B),
    onSecondary: Colors.white,
    secondaryContainer: Color(0xFFB2DFDB),
    onSecondaryContainer: Color(0xFF004038),
    tertiary: Color(0xFFFFA000),
    onTertiary: Colors.black,
    background: Color(0xFFF8F5FC),
    onBackground: Color(0xFF1B121E),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF1B121E),
    surfaceVariant: Color(0xFFF2EDF8),
    onSurfaceVariant: Color(0xFF4A4254),
    inverseSurface: Color(0xFF2E2535),
    inversePrimary: Color(0xFFC176FF),
    surfaceTint: Color(0xFF6A1B9A),
    outline: Color(0xFFB9A9C8),
    outlineVariant: Color(0xFFE4D9F1),
    shadow: Color(0x19000000),
    error: Color(0xFFC62828),
    onError: Colors.white,
    success: Color(0xFF2E7D32),
    warning: Color(0xFFFF8F00),
    info: Color(0xFF0288D1),
    emergency: Color(0xFFD32F2F),
    darkSurface: Color(0xFF23182C),
    onDarkSurface: Color(0xFFE5DFFF),
    darkBackground: Color(0xFF1A1422),
    onDarkBackground: Color(0xFFE5DFFF),
    gradientStart: Color(0xFF6A1B9A),
    gradientEnd: Color(0xFF00897B),
  ),
  spacing: gerayeSpacingTokens,
  shapes: gerayeShapeTokens,
  typography: gerayeTypographyTokens,
);

const List<ThemeTokens> availableThemes = [
  gerayeThemeTokens,
  partnerClinicThemeTokens,
];
