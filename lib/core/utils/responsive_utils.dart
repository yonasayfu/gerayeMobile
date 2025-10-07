import 'package:flutter/material.dart';

/// Utility class for responsive design
class ResponsiveUtils {
  /// Returns true if the screen is considered small (mobile portrait)
  static bool isSmallScreen(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  /// Returns true if the screen is considered medium (tablet portrait or mobile landscape)
  static bool isMediumScreen(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1200;
  }

  /// Returns true if the screen is considered large (tablet landscape or desktop)
  static bool isLargeScreen(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1200;
  }

  /// Returns the appropriate padding based on screen size
  static double getPadding(BuildContext context) {
    if (isSmallScreen(context)) {
      return 16.0;
    } else if (isMediumScreen(context)) {
      return 24.0;
    } else {
      return 32.0;
    }
  }

  /// Returns the appropriate card width based on screen size
  static double getCardWidth(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    
    if (isSmallScreen(context)) {
      return screenWidth - 32; // Full width with margins
    } else if (isMediumScreen(context)) {
      return screenWidth * 0.8; // 80% of screen width
    } else {
      return 600; // Fixed width for large screens
    }
  }

  /// Returns the appropriate font size multiplier based on screen size
  static double getFontSizeMultiplier(BuildContext context) {
    if (isSmallScreen(context)) {
      return 1.0;
    } else if (isMediumScreen(context)) {
      return 1.1;
    } else {
      return 1.2;
    }
  }

  /// Returns the appropriate icon size based on screen size
  static double getIconSize(BuildContext context) {
    if (isSmallScreen(context)) {
      return 24.0;
    } else if (isMediumScreen(context)) {
      return 28.0;
    } else {
      return 32.0;
    }
  }

  /// Returns the appropriate button height based on screen size
  static double getButtonHeight(BuildContext context) {
    if (isSmallScreen(context)) {
      return 48.0;
    } else if (isMediumScreen(context)) {
      return 52.0;
    } else {
      return 56.0;
    }
  }

  /// Builds a responsive grid with appropriate cross-axis count
  static SliverGridDelegate buildResponsiveGridDelegate(BuildContext context) {
    int crossAxisCount;
    
    if (isSmallScreen(context)) {
      crossAxisCount = 1; // Single column on small screens
    } else if (isMediumScreen(context)) {
      crossAxisCount = 2; // Two columns on medium screens
    } else {
      crossAxisCount = 3; // Three columns on large screens
    }

    return SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: crossAxisCount,
      crossAxisSpacing: 16.0,
      mainAxisSpacing: 16.0,
      childAspectRatio: 1.2,
    );
  }

  /// Builds a responsive layout with appropriate number of columns
  static int getColumnCount(BuildContext context) {
    if (isSmallScreen(context)) {
      return 1; // Single column on small screens
    } else if (isMediumScreen(context)) {
      return 2; // Two columns on medium screens
    } else {
      return 3; // Three columns on large screens
    }
  }

  /// Returns appropriate spacing based on screen size
  static double getSpacing(BuildContext context, {double small = 8.0, double medium = 16.0, double large = 24.0}) {
    if (isSmallScreen(context)) {
      return small;
    } else if (isMediumScreen(context)) {
      return medium;
    } else {
      return large;
    }
  }
}