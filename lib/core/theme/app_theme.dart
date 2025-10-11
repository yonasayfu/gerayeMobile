import 'package:flutter/material.dart';

import 'tokens/theme_tokens.dart';

class AppTheme {
  static ThemeData get lightTheme => _buildTheme(
        Brightness.light,
        gerayeThemeTokens,
      );

  static ThemeData get darkTheme => _buildTheme(
        Brightness.dark,
        gerayeThemeTokens,
      );

  static ThemeData lightWith(ThemeTokens tokens) =>
      _buildTheme(Brightness.light, tokens);

  static ThemeData darkWith(ThemeTokens tokens) =>
      _buildTheme(Brightness.dark, tokens);

  static ThemeData _buildTheme(Brightness brightness, ThemeTokens tokens) {
    final colors = tokens.colors;
    final spacing = tokens.spacing;
    final shapes = tokens.shapes;

    final baseScheme = ColorScheme.fromSeed(
      seedColor: colors.primary,
      brightness: brightness,
    );

    final colorScheme = baseScheme.copyWith(
      primary: colors.primary,
      onPrimary: colors.onPrimary,
      primaryContainer: colors.primaryContainer,
      onPrimaryContainer: colors.onPrimaryContainer,
      secondary: colors.secondary,
      onSecondary: colors.onSecondary,
      secondaryContainer: colors.secondaryContainer,
      onSecondaryContainer: colors.onSecondaryContainer,
      tertiary: colors.tertiary,
      onTertiary: colors.onTertiary,
      background: brightness == Brightness.dark
          ? colors.darkBackground
          : colors.background,
      onBackground: brightness == Brightness.dark
          ? colors.onDarkBackground
          : colors.onBackground,
      surface:
          brightness == Brightness.dark ? colors.darkSurface : colors.surface,
      onSurface: brightness == Brightness.dark
          ? colors.onDarkSurface
          : colors.onSurface,
      surfaceVariant: colors.surfaceVariant,
      onSurfaceVariant: colors.onSurfaceVariant,
      inverseSurface: colors.inverseSurface,
      inversePrimary: colors.inversePrimary,
      surfaceTint: colors.surfaceTint,
      outline: colors.outline,
      outlineVariant: colors.outlineVariant,
      shadow: colors.shadow,
      error: colors.error,
      onError: colors.onError,
    );

    final textTheme = TextTheme(
      headlineLarge: tokens.typography.headlineLarge
          .copyWith(color: colors.primary),
      headlineMedium: tokens.typography.headlineMedium
          .copyWith(color: colors.primary),
      headlineSmall: tokens.typography.headlineSmall
          .copyWith(color: colors.primary),
      titleLarge: tokens.typography.titleLarge
          .copyWith(color: colorScheme.onSurface),
      titleMedium: tokens.typography.titleMedium
          .copyWith(color: colorScheme.onSurfaceVariant),
      titleSmall: tokens.typography.titleSmall
          .copyWith(color: colorScheme.onSurfaceVariant),
      bodyLarge: tokens.typography.bodyLarge
          .copyWith(color: colorScheme.onSurface),
      bodyMedium: tokens.typography.bodyMedium
          .copyWith(color: colorScheme.onSurfaceVariant),
      bodySmall: tokens.typography.bodySmall
          .copyWith(color: colorScheme.onSurfaceVariant),
      labelLarge: tokens.typography.labelLarge
          .copyWith(color: colorScheme.onSurface),
      labelMedium: tokens.typography.labelMedium
          .copyWith(color: colorScheme.onSurfaceVariant),
      labelSmall: tokens.typography.labelSmall
          .copyWith(color: colorScheme.onSurfaceVariant),
    );

    final surfaceColor =
        brightness == Brightness.dark ? colors.darkSurface : colors.surface;
    final onSurfaceColor = brightness == Brightness.dark
        ? colors.onDarkSurface
        : colors.onSurface;
    final scaffoldBackground = brightness == Brightness.dark
        ? colors.darkBackground
        : colors.background;

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 1,
        backgroundColor: surfaceColor,
        foregroundColor: onSurfaceColor,
        titleTextStyle: tokens.typography.titleLarge.copyWith(
          color: onSurfaceColor,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 4,
        color: surfaceColor,
        shadowColor: colors.shadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shapes.large),
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          backgroundColor: colors.primary,
          foregroundColor: colors.onPrimary,
          padding: EdgeInsets.symmetric(
            horizontal: spacing.large,
            vertical: spacing.small + 4,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(shapes.medium),
          ),
          textStyle: tokens.typography.labelLarge.copyWith(
            color: colors.onPrimary,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.primary,
          side: BorderSide(color: colors.primary),
          padding: EdgeInsets.symmetric(
            horizontal: spacing.large,
            vertical: spacing.small + 2,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(shapes.medium),
          ),
          textStyle: tokens.typography.labelLarge.copyWith(
            color: colors.primary,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor:
            brightness == Brightness.dark ? colors.darkSurface : colors.surface,
        contentPadding: EdgeInsets.symmetric(
          horizontal: spacing.large,
          vertical: spacing.small + 2,
        ),
        labelStyle: tokens.typography.labelMedium
            .copyWith(color: colorScheme.onSurfaceVariant),
        hintStyle: tokens.typography.bodySmall
            .copyWith(color: colorScheme.onSurfaceVariant),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes.medium),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes.medium),
          borderSide: BorderSide(color: colorScheme.outlineVariant),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes.medium),
          borderSide: BorderSide(color: colors.primary, width: 1.6),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(shapes.medium),
          borderSide: BorderSide(color: colors.error, width: 1.4),
        ),
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        type: BottomNavigationBarType.fixed,
        selectedItemColor: colors.primary,
        unselectedItemColor: colorScheme.onSurfaceVariant,
        backgroundColor: surfaceColor,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceVariant,
        selectedColor: colors.primaryContainer,
        labelStyle: tokens.typography.labelMedium.copyWith(
          color: colorScheme.onSurface,
        ),
        secondaryLabelStyle: tokens.typography.labelMedium.copyWith(
          color: colors.primary,
        ),
        padding: EdgeInsets.symmetric(
          horizontal: spacing.small,
          vertical: spacing.xSmall,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shapes.small),
        ),
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: colors.inverseSurface,
        contentTextStyle: tokens.typography.bodyMedium.copyWith(
          color: colors.onDarkSurface,
        ),
        actionTextColor: colors.inversePrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shapes.medium),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colors.primary,
        foregroundColor: colors.onPrimary,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(shapes.large),
        ),
      ),
      iconTheme: IconThemeData(color: colorScheme.onSurface),
    );
  }
}
