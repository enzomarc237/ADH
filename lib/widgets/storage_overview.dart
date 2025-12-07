import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

/// Storage overview widget for sidebar
/// Shows storage usage with progress bar and upgrade button
class StorageOverview extends StatelessWidget {
  final double usedGB;
  final double totalGB;
  final VoidCallback? onUpgradePressed;

  const StorageOverview({
    super.key,
    this.usedGB = 0,
    this.totalGB = 100,
    this.onUpgradePressed,
  });

  @override
  Widget build(BuildContext context) {
    final percentage = totalGB > 0 ? (usedGB / totalGB).clamp(0.0, 1.0) : 0.0;

    return Container(
      margin: const EdgeInsets.all(AppTheme.spacingMd),
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.of(context).backgroundLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // Header with icon
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: AppTheme.of(context)
                      .primaryOrange
                      .withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Icon(
                  CupertinoIcons.cloud_fill,
                  size: 16,
                  color: AppTheme.of(context).primaryOrange,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              Text(
                'Storage Overview',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.of(context).textPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppTheme.spacingMd),
          // Usage text
          Text(
            '${usedGB.toStringAsFixed(2)} GB of ${totalGB.toStringAsFixed(0)} GB used',
            style: AppTheme.bodySmall(context),
          ),
          const SizedBox(height: AppTheme.spacingSm),
          // Progress bar
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: AppTheme.of(context).borderLight,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: percentage,
              child: Container(
                decoration: BoxDecoration(
                  color: _getProgressColor(context, percentage),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppTheme.spacingMd),
          // Upgrade button
          GestureDetector(
            onTap: onUpgradePressed,
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: AppTheme.spacingSm),
              decoration: BoxDecoration(
                color: AppTheme.of(context).primaryOrange,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: const Center(
                child: Text(
                  'Upgrade Plan',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: CupertinoColors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Color _getProgressColor(BuildContext context, double percentage) {
    if (percentage > 0.9) {
      return AppTheme.of(context).error;
    } else if (percentage > 0.7) {
      return AppTheme.of(context).warning;
    }
    return AppTheme.of(context).primaryOrange;
  }
}
