import 'package:flutter/cupertino.dart';
import 'package:macos_ui/macos_ui.dart';

/// Advanced elevation & shadow system for macOS-style depth
/// Provides context-aware shadows that adapt to light/dark themes
class AppShadows {
  /// Elevation 0 (Baseline) - No shadow
  static List<BoxShadow> elevation0(BuildContext context) => [];

  /// Elevation 1 (Subtle) - Soft shadow for hovered elements
  static List<BoxShadow> elevation1(BuildContext context) {
    final isDark = MacosTheme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? const Color(0x1A000000)
            : const Color(0x0DCCCCCC),
        blurRadius: 4,
        offset: const Offset(0, 1),
      ),
    ];
  }

  /// Elevation 2 (Standard Cards) - Used for most interactive elements
  static List<BoxShadow> elevation2(BuildContext context) {
    final isDark = MacosTheme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? const Color(0x40000000)
            : const Color(0x14CCCCCC),
        blurRadius: 12,
        offset: const Offset(0, 4),
        spreadRadius: -1,
      ),
    ];
  }

  /// Elevation 3 (Modal/Dialog) - For floating elements
  static List<BoxShadow> elevation3(BuildContext context) {
    final isDark = MacosTheme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? const Color(0x59000000)
            : const Color(0x1FCCCCCC),
        blurRadius: 20,
        offset: const Offset(0, 8),
        spreadRadius: 0,
      ),
    ];
  }

  /// Elevation 4 (Prominent) - For important overlays
  static List<BoxShadow> elevation4(BuildContext context) {
    final isDark = MacosTheme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? const Color(0x73000000)
            : const Color(0x26CCCCCC),
        blurRadius: 28,
        offset: const Offset(0, 12),
        spreadRadius: 0,
      ),
    ];
  }

  /// Get shadow based on interaction state
  static List<BoxShadow> forState(
    BuildContext context, {
    required bool isHovered,
    required bool isPressed,
    bool isFocused = false,
  }) {
    if (isPressed) {
      return elevation2(context);
    } else if (isHovered) {
      return elevation1(context);
    } else if (isFocused) {
      return elevation2(context);
    }
    return elevation0(context);
  }
}
