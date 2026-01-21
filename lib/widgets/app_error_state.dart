import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_button.dart';

/// Error state presentation with recovery options
/// Shows helpful error messages and actionable recovery steps
class AppErrorState extends StatelessWidget {
  final String title;
  final String description;
  final String? errorDetails;
  final VoidCallback? onRetry;
  final VoidCallback? onViewDetails;
  final String? supportLink;
  final bool isExpanded;

  const AppErrorState({
    Key? key,
    required this.title,
    required this.description,
    this.errorDetails,
    this.onRetry,
    this.onViewDetails,
    this.supportLink,
    this.isExpanded = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Center(
      child: SingleChildScrollView(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 500),
          padding: EdgeInsets.all(AppTheme.spacingLg),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Error icon
              Icon(
                Icons.error_outline,
                size: 64.0,
                color: colors.error.withValues(alpha: 0.4),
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
              // Error details (if provided)
              if (errorDetails != null && errorDetails!.isNotEmpty) ...[
                Container(
                  padding: EdgeInsets.all(AppTheme.spacingMd),
                  decoration: BoxDecoration(
                    color: colors.accentedLayer,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                    border: Border.all(color: colors.borderLight),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Error Details',
                        style: AppTheme.caption(context, color: colors.textSecondary),
                      ),
                      SizedBox(height: AppTheme.spacingSm),
                      Text(
                        errorDetails!,
                        style: AppTheme.code(context, color: colors.textSecondary),
                        maxLines: 3,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                SizedBox(height: AppTheme.spacingLg),
              ],
              // Action buttons
              Wrap(
                spacing: AppTheme.spacingSm,
                runSpacing: AppTheme.spacingSm,
                alignment: WrapAlignment.center,
                children: [
                  if (onRetry != null)
                    AppButton(
                      label: 'Retry',
                      onPressed: onRetry,
                      icon: const Icon(Icons.refresh, size: 16),
                    ),
                  if (onViewDetails != null)
                    AppButton(
                      label: 'View Details',
                      onPressed: onViewDetails,
                      variant: AppButtonVariant.secondary,
                      icon: const Icon(Icons.expand_more, size: 16),
                    ),
                ],
              ),
              if (supportLink != null) ...[
                SizedBox(height: AppTheme.spacingMd),
                GestureDetector(
                  onTap: () {
                    // TODO: Open support link
                  },
                  child: Text(
                    'Contact Support',
                    style: AppTheme.bodyRegular(
                      context,
                      color: colors.info,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
