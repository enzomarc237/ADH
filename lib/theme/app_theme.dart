import 'package:flutter/cupertino.dart';

/// App-wide theme colors and styling constants
/// Designed to match the modern file management UI reference design
import 'package:macos_ui/macos_ui.dart';

abstract class AppColors {
  // Primary brand colors
  Color get primaryOrange;
  Color get primaryOrangeLight;
  Color get primaryOrangeDark;

  // Background colors
  Color get backgroundLight;
  Color get backgroundCard;
  Color get backgroundSidebar;

  // Text colors
  Color get textPrimary;
  Color get textSecondary;
  Color get textMuted;

  // Border colors
  Color get borderLight;
  Color get borderMedium;

  // Status colors
  Color get success;
  Color get warning;
  Color get error;
  Color get info;
}

class AppColorsLight implements AppColors {
  @override
  Color get primaryOrange => const Color(0xFFFF6B35);
  @override
  Color get primaryOrangeLight => const Color(0xFFFF8B5C);
  @override
  Color get primaryOrangeDark => const Color(0xFFE55A2B);

  @override
  Color get backgroundLight => const Color(0xFFFAFAFA);
  @override
  Color get backgroundCard => const Color(0xFFFFFFFF);
  @override
  Color get backgroundSidebar => const Color(0xFFF5F5F7);

  @override
  Color get textPrimary => const Color(0xFF1A1A1A);
  @override
  Color get textSecondary => const Color(0xFF6B7280);
  @override
  Color get textMuted => const Color(0xFF9CA3AF);

  @override
  Color get borderLight => const Color(0xFFE5E7EB);
  @override
  Color get borderMedium => const Color(0xFFD1D5DB);

  @override
  Color get success => const Color(0xFF10B981);
  @override
  Color get warning => const Color(0xFFF59E0B);
  @override
  Color get error => const Color(0xFFEF4444);
  @override
  Color get info => const Color(0xFF3B82F6);
}

class AppColorsDark implements AppColors {
  @override
  Color get primaryOrange => const Color(0xFFFF6B35); // Keep brand color
  @override
  Color get primaryOrangeLight => const Color(0xFFFF8B5C);
  @override
  Color get primaryOrangeDark => const Color(0xFFE55A2B);

  @override
  Color get backgroundLight => const Color(0xFF1E1E1E);
  @override
  Color get backgroundCard => const Color(0xFF2C2C2C);
  @override
  Color get backgroundSidebar => const Color(0xFF252525);

  @override
  Color get textPrimary => const Color(0xFFE5E5E5);
  @override
  Color get textSecondary => const Color(0xFFA3A3A3);
  @override
  Color get textMuted => const Color(0xFF737373);

  @override
  Color get borderLight => const Color(0xFF404040);
  @override
  Color get borderMedium => const Color(0xFF525252);

  @override
  Color get success => const Color(0xFF10B981);
  @override
  Color get warning => const Color(0xFFF59E0B);
  @override
  Color get error => const Color(0xFFEF4444);
  @override
  Color get info => const Color(0xFF3B82F6);
}

class AppTheme {
  static final AppColorsLight _light = AppColorsLight();
  static final AppColorsDark _dark = AppColorsDark();

  static AppColors of(BuildContext context) {
    final brightness = MacosTheme.of(context).brightness;
    return brightness == Brightness.dark ? _dark : _light;
  }

  // Helper getters for static access if absolutely needed (try to avoid)
  static AppColors get light => _light;
  static AppColors get dark => _dark;

  // Shortcuts to specific static values that don't change (Dimensions, etc)

  // Shadows (Adaptive?)
  static List<BoxShadow> cardShadow(BuildContext context) {
    final isDark = MacosTheme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? const Color(0x40000000)
            : CupertinoColors.systemGrey.withValues(alpha: 0.1),
        blurRadius: 8,
        offset: const Offset(0, 2),
      ),
    ];
  }

  static List<BoxShadow> cardShadowHover(BuildContext context) {
    final isDark = MacosTheme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark
            ? const Color(0x60000000)
            : CupertinoColors.systemGrey.withValues(alpha: 0.15),
        blurRadius: 12,
        offset: const Offset(0, 4),
      ),
    ];
  }

  // Border radius
  static const double radiusSmall = 4.0;
  static const double radiusMedium = 8.0;
  static const double radiusLarge = 12.0;

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 24.0;
  static const double spacingXxl = 32.0;

  // Text styles - These need to be dynamic too if they hardcoded colors
  // But usually we just use the typography from context or apply colors on top
  // Let's keep these as base styles but remove color if possible, or add color copier

  static TextStyle headingLarge(BuildContext context) => TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: of(context).textPrimary,
        letterSpacing: -0.5,
      );

  static TextStyle headingMedium(BuildContext context) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: of(context).textPrimary,
      );

  static TextStyle headingSmall(BuildContext context) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: of(context).textPrimary,
      );

  static TextStyle bodyLarge(BuildContext context) => TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        color: of(context).textPrimary,
      );

  static TextStyle bodyMedium(BuildContext context) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        color: of(context).textSecondary,
      );

  static TextStyle bodySmall(BuildContext context) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: of(context).textMuted,
      );

  static TextStyle labelMedium(BuildContext context) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: of(context).textSecondary,
      );

  // MacosThemeData generator
  static MacosThemeData getMacosThemeData(Brightness brightness) {
    final colors = brightness == Brightness.dark ? _dark : _light;
    return MacosThemeData(
      brightness: brightness,
      primaryColor: colors.primaryOrange,
      canvasColor: colors.backgroundLight,
      typography: MacosTypography(
        color: colors.textPrimary,
        // We can customize more here if needed
      ),
      // Add other overrides as needed to match our design system
    );
  }
}
