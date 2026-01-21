import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';
import 'app_button.dart';

/// Empty state design for when no content is available
/// Provides helpful guidance and actionable next steps
class AppEmptyState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final List<AppEmptyStateAction> actions;
  final Color? iconColor;
  final double iconSize;

  const AppEmptyState({
    Key? key,
    required this.icon,
    required this.title,
    required this.description,
    this.actions = const [],
    this.iconColor,
    this.iconSize = 64.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final effectiveIconColor = iconColor ?? colors.primaryAccent.withValues(alpha: 0.4);

    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 400),
          padding: EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Icon
              Icon(
                icon,
                size: iconSize,
                color: effectiveIconColor,
              ),
              SizedBox(height: AppTheme.spacingLg),
              // Title
              Text(
                title,
                style: AppTheme.heading3(context),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppTheme.spacingMd),
              // Description
              Text(
                description,
                style: AppTheme.bodyRegular(context, color: colors.textSecondary),
                textAlign: TextAlign.center,
              ),
              SizedBox(height: AppTheme.spacingLg),
              // Actions
              if (actions.isNotEmpty) ...[
                Wrap(
                  spacing: AppTheme.spacingSm,
                  runSpacing: AppTheme.spacingSm,
                  alignment: WrapAlignment.center,
                  children: actions.map((action) {
                    return AppButton(
                      label: action.label,
                      onPressed: action.onPressed,
                      variant: action.variant,
                      icon: action.icon != null
                          ? Icon(
                              action.icon,
                              size: 16,
                            )
                          : null,
                    );
                  }).toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class AppEmptyStateAction {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;

  AppEmptyStateAction({
    required this.label,
    this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
  });
}
