import 'package:flutter/material.dart';
import 'package:flutter/services.dart'; // Add this import for LogicalKeyboardKey

/// Utility class for accessibility features
class AccessibilityUtils {
  /// Returns appropriate text scaling based on user preferences
  static double getTextScaleFactor(BuildContext context) {
    return MediaQuery.of(context).textScaleFactor;
  }

  /// Returns appropriate font size with accessibility scaling
  static double getScaledFontSize(BuildContext context, double baseFontSize) {
    final textScaleFactor = getTextScaleFactor(context);
    // Limit maximum scaling to prevent layout issues
    final clampedScaleFactor = textScaleFactor > 2.0 ? 2.0 : textScaleFactor;
    return baseFontSize * clampedScaleFactor;
  }

  /// Builds a semantic container with appropriate labels
  static Widget buildSemanticContainer({
    required Widget child,
    required String label,
    String? hint,
    bool enabled = true,
    bool selected = false,
    VoidCallback? onTap,
  }) {
    return Semantics(
      label: label,
      hint: hint,
      enabled: enabled,
      selected: selected,
      button: onTap != null,
      child: child,
    );
  }

  /// Builds an accessible text widget with proper semantics
  static Widget buildAccessibleText(
    String text, {
    TextStyle? style,
    TextAlign? textAlign,
    int? maxLines,
    TextOverflow? overflow,
    String? semanticsLabel,
  }) {
    return Semantics(
      label: semanticsLabel ?? text,
      child: Text(
        text,
        style: style,
        textAlign: textAlign,
        maxLines: maxLines,
        overflow: overflow,
      ),
    );
  }

  /// Builds an accessible icon button
  static Widget buildAccessibleIconButton({
    required IconData icon,
    required VoidCallback onPressed,
    required String tooltip,
    Color? color,
    double? iconSize,
    String? semanticsLabel,
  }) {
    return Semantics(
      label: semanticsLabel ?? tooltip,
      button: true,
      child: IconButton(
        icon: Icon(icon, color: color, size: iconSize),
        onPressed: onPressed,
        tooltip: tooltip,
      ),
    );
  }

  /// Builds an accessible switch with proper labeling
  static Widget buildAccessibleSwitch({
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
    String? semanticLabel,
  }) {
    return Semantics(
      label: semanticLabel ?? label,
      toggled: value,
      child: Row(
        children: [
          Expanded(
            child: Text(label),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  /// Builds an accessible slider with proper labeling
  static Widget buildAccessibleSlider({
    required String label,
    required double value,
    required double min,
    required double max,
    required ValueChanged<double> onChanged,
    String? semanticLabel,
  }) {
    return Semantics(
      label: semanticLabel ?? label,
      value: value.toStringAsFixed(1),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$label: ${value.toStringAsFixed(1)}'),
          Slider(
            value: value,
            min: min,
            max: max,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }

  /// Returns appropriate contrast color for accessibility
  static Color getContrastColor(Color backgroundColor) {
    // Calculate luminance to determine contrast
    final luminance = backgroundColor.computeLuminance();
    return luminance > 0.5 ? Colors.black : Colors.white;
  }

  /// Ensures minimum contrast ratio for text
  static Color ensureContrast(Color textColor, Color backgroundColor, {double minContrast = 4.5}) {
    // Simplified contrast check - in a real implementation, you would calculate actual contrast ratio
    final textLuminance = textColor.computeLuminance();
    final backgroundLuminance = backgroundColor.computeLuminance();
    
    // If contrast is too low, adjust the text color
    if ((textLuminance - backgroundLuminance).abs() < 0.3) {
      return textLuminance > 0.5 ? Colors.black : Colors.white;
    }
    
    return textColor;
  }

  /// Builds a focusable widget with keyboard navigation support
  static Widget buildFocusableWidget({
    required Widget child,
    required VoidCallback onFocus,
    required VoidCallback onBlur,
    required VoidCallback onActivate,
    bool canRequestFocus = true,
  }) {
    return Focus(
      canRequestFocus: canRequestFocus,
      onFocusChange: (hasFocus) {
        if (hasFocus) {
          onFocus();
        } else {
          onBlur();
        }
      },
      onKey: (node, event) {
        if (event.logicalKey == LogicalKeyboardKey.enter || 
            event.logicalKey == LogicalKeyboardKey.space) {
          onActivate();
          return KeyEventResult.handled;
        }
        return KeyEventResult.ignored;
      },
      child: child,
    );
  }
}