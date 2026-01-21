import 'package:flutter/cupertino.dart';

/// App-wide theme colors and styling constants
/// Designed to match the modern file management UI reference design
import 'package:macos_ui/macos_ui.dart';

abstract class AppColors {
  // Primary brand colors
  Color get primaryAccent;
  Color get secondaryAccent;

  // Background layer system (light theme)
  Color get baseBackground;
  Color get cardLayerOne;
  Color get elevatedLayerTwo;
  Color get accentedLayer;
  Color get hoverLayer;

  // Text colors
  Color get textPrimary;
  Color get textSecondary;
  Color get textTertiary;
  Color get textDisabled;
  Color get textInverted;

  // Border colors
  Color get borderLight;
  Color get borderMedium;

  // Status & Semantic colors
  Color get success;
  Color get warning;
  Color get error;
  Color get info;
  Color get neutral;
}

class AppColorsLight implements AppColors {
  @override
  Color get primaryAccent => const Color(0xFFFF9500); // Warm amber
  @override
  Color get secondaryAccent => const Color(0xFF5B5BFF); // Blue-purple

  @override
  Color get baseBackground => const Color(0xFFFFFFFF); // Pure white
  @override
  Color get cardLayerOne => const Color(0xFFFAFBFC); // Almost white
  @override
  Color get elevatedLayerTwo => const Color(0xFFF5F5F7); // Sidebar layer
  @override
  Color get accentedLayer => const Color(0xFFEAEAEC); // Input fields
  @override
  Color get hoverLayer => const Color(0xFFE8E8EB); // Hover states

  @override
  Color get textPrimary => const Color(0xFF1D1D1F); // Almost black
  @override
  Color get textSecondary => const Color(0xFF65656B); // Medium gray
  @override
  Color get textTertiary => const Color(0xFF86868B); // Lighter gray
  @override
  Color get textDisabled => const Color(0xFFD2D2D7); // Very light gray
  @override
  Color get textInverted => const Color(0xFFF5F5F7); // Off-white

  @override
  Color get borderLight => const Color(0xFFE5E7EB);
  @override
  Color get borderMedium => const Color(0xFFD1D5DB);

  @override
  Color get success => const Color(0xFF34C759); // iOS green
  @override
  Color get warning => const Color(0xFFFF9500); // iOS orange
  @override
  Color get error => const Color(0xFFFF3B30); // iOS red
  @override
  Color get info => const Color(0xFF00B0FF); // iOS blue
  @override
  Color get neutral => const Color(0xFF8E8E93); // iOS gray
}

class AppColorsDark implements AppColors {
  @override
  Color get primaryAccent => const Color(0xFFFF9500); // Warm amber
  @override
  Color get secondaryAccent => const Color(0xFF5B5BFF); // Blue-purple

  @override
  Color get baseBackground => const Color(0xFF000000); // Pure black
  @override
  Color get cardLayerOne => const Color(0xFF1C1C1E); // Near-black cards
  @override
  Color get elevatedLayerTwo => const Color(0xFF2C2C2E); // Elevated containers
  @override
  Color get accentedLayer => const Color(0xFF3A3A3C); // Input fields
  @override
  Color get hoverLayer => const Color(0xFF424245); // Hover states

  @override
  Color get textPrimary => const Color(0xFFF5F5F7); // Off-white
  @override
  Color get textSecondary => const Color(0xFFA1A1A6); // Medium gray
  @override
  Color get textTertiary => const Color(0xFF76767A); // Lighter gray
  @override
  Color get textDisabled => const Color(0xFF555559); // Disabled state
  @override
  Color get textInverted => const Color(0xFF1D1D1F); // Almost black

  @override
  Color get borderLight => const Color(0xFF404040);
  @override
  Color get borderMedium => const Color(0xFF525252);

  @override
  Color get success => const Color(0xFF34C759); // iOS green
  @override
  Color get warning => const Color(0xFFFF9500); // iOS orange
  @override
  Color get error => const Color(0xFFFF3B30); // iOS red
  @override
  Color get info => const Color(0xFF00B0FF); // iOS blue
  @override
  Color get neutral => const Color(0xFF8E8E93); // iOS gray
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
  static const double radiusLarge = 10.0;
  static const double radiusXL = 16.0;
  static const double radiusXXL = 20.0;

  // Spacing
  static const double spacingXs = 4.0;
  static const double spacingSm = 8.0;
  static const double spacingMd = 12.0;
  static const double spacingLg = 16.0;
  static const double spacingXl = 24.0;
  static const double spacingXxl = 32.0;
  static const double spacingXxxl = 48.0;

  // Modern typography scale with comprehensive styling

  // Display/Hero - 48px, 700 weight, -0.5px letter-spacing
  static TextStyle displayHero(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 48,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color ?? of(context).textPrimary,
        height: 1.2,
      );

  // Heading 1 - 32px, 700 weight, -0.3px letter-spacing
  static TextStyle heading1(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color ?? of(context).textPrimary,
        height: 1.2,
      );

  // Heading 2 - 24px, 600 weight, -0.2px letter-spacing
  static TextStyle heading2(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: color ?? of(context).textPrimary,
        height: 1.2,
      );

  // Heading 3 - 20px, 600 weight
  static TextStyle heading3(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        color: color ?? of(context).textPrimary,
        height: 1.2,
      );

  // Heading 4 - 16px, 600 weight
  static TextStyle heading4(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: color ?? of(context).textPrimary,
        height: 1.2,
      );

  // Body Large - 15px, 400 weight, line-height 1.5
  static TextStyle bodyLarge(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
        color: color ?? of(context).textPrimary,
        height: 1.5,
      );

  // Body Regular - 13px, 400 weight, line-height 1.6
  static TextStyle bodyRegular(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.3,
        color: color ?? of(context).textSecondary,
        height: 1.6,
      );

  // Body Small - 12px, 400 weight, line-height 1.5
  static TextStyle bodySmall(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        color: color ?? of(context).textTertiary,
        height: 1.5,
      );

  // Caption - 11px, 500 weight
  static TextStyle caption(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: color ?? of(context).textTertiary,
      );

  // Code/Monospace - 13px, 400 weight, monospace
  static TextStyle code(BuildContext context, {Color? color}) => TextStyle(
        fontSize: 13,
        fontWeight: FontWeight.w400,
        fontFamily: 'Monaco',
        color: color ?? of(context).textSecondary,
        height: 1.5,
      );

  // Helper method to create disabled variant
  static TextStyle disabled(TextStyle style) => style.copyWith(
        color: style.color?.withValues(alpha: 0.5),
      );

  // Backward compatibility aliases
  static TextStyle headingLarge(BuildContext context) => heading2(context);
  static TextStyle headingMedium(BuildContext context) => heading3(context);
  static TextStyle headingSmall(BuildContext context) => heading4(context);
  static TextStyle bodyMedium(BuildContext context) => bodyRegular(context);
  static TextStyle labelMedium(BuildContext context) => caption(context);

  // MacosThemeData generator
  static MacosThemeData getMacosThemeData(Brightness brightness) {
    final colors = brightness == Brightness.dark ? _dark : _light;
    return MacosThemeData(
      brightness: brightness,
      primaryColor: colors.primaryAccent,
      canvasColor: colors.baseBackground,
      typography: MacosTypography(
        color: colors.textPrimary,
        // We can customize more here if needed
      ),
      // Add other overrides as needed to match our design system
    );
  }
}
