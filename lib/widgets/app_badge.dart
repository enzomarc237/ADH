import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Badge/pill widget for labels and tags
/// Supports various colors and styles
class AppBadge extends StatelessWidget {
  final String label;
  final Color? backgroundColor;
  final Color? textColor;
  final IconData? icon;
  final VoidCallback? onRemove;
  final double borderRadius;

  const AppBadge({
    Key? key,
    required this.label,
    this.backgroundColor,
    this.textColor,
    this.icon,
    this.onRemove,
    this.borderRadius = AppTheme.radiusXL,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final effectiveBackgroundColor = backgroundColor ?? colors.elevatedLayerTwo;
    final effectiveTextColor = textColor ?? colors.textPrimary;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: AppTheme.spacingMd,
        vertical: AppTheme.spacingSm,
      ),
      decoration: BoxDecoration(
        color: effectiveBackgroundColor,
        borderRadius: BorderRadius.circular(borderRadius),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: effectiveTextColor),
            SizedBox(width: AppTheme.spacingXs),
          ],
          Text(
            label,
            style: AppTheme.caption(context, color: effectiveTextColor),
          ),
          if (onRemove != null) ...[
            SizedBox(width: AppTheme.spacingXs),
            GestureDetector(
              onTap: onRemove,
              child: Icon(Icons.close, size: 14, color: effectiveTextColor),
            ),
          ],
        ],
      ),
    );
  }
}

/// Semantic badge variants
class AppStatusBadge extends StatelessWidget {
  final String label;
  final AppStatusBadgeType type;
  final VoidCallback? onRemove;

  const AppStatusBadge({
    Key? key,
    required this.label,
    required this.type,
    this.onRemove,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final (bgColor, textColor, icon) = _getColorsForType(colors);

    return AppBadge(
      label: label,
      backgroundColor: bgColor,
      textColor: textColor,
      icon: icon,
      onRemove: onRemove,
    );
  }

  (Color, Color, IconData?) _getColorsForType(AppColors colors) {
    return switch (type) {
      AppStatusBadgeType.success => (
          colors.success.withValues(alpha: 0.2),
          colors.success,
          Icons.check,
        ),
      AppStatusBadgeType.error => (
          colors.error.withValues(alpha: 0.2),
          colors.error,
          Icons.close,
        ),
      AppStatusBadgeType.warning => (
          colors.warning.withValues(alpha: 0.2),
          colors.warning,
          Icons.warning,
        ),
      AppStatusBadgeType.info => (
          colors.info.withValues(alpha: 0.2),
          colors.info,
          Icons.info,
        ),
      AppStatusBadgeType.neutral => (
          colors.accentedLayer,
          colors.textSecondary,
          null,
        ),
    };
  }
}

enum AppStatusBadgeType {
  success,
  error,
  warning,
  info,
  neutral,
}
