import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';
import '../models/screenshot.dart';
import 'dashboard_header.dart';
import 'recommended_section.dart';

/// Main Dashboard view displaying welcome header and content sections
/// This is the default view when "Dashboard" is selected in the sidebar
class DashboardView extends StatelessWidget {
  final String? userName;
  final VoidCallback? onUploadPressed;
  final VoidCallback? onCreatePressed;
  final int totalScreenshots;
  final int favoriteCount;
  final int categoryCount;
  final int tagCount;
  final List<String> categories;
  final List<Screenshot> recentScreenshots;
  final Function(Screenshot)? onScreenshotTap;

  const DashboardView({
    super.key,
    this.userName,
    this.onUploadPressed,
    this.onCreatePressed,
    this.totalScreenshots = 0,
    this.favoriteCount = 0,
    this.categoryCount = 0,
    this.tagCount = 0,
    this.categories = const [],
    this.recentScreenshots = const [],
    this.onScreenshotTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppTheme.of(context).backgroundLight,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Welcome header with action buttons
          DashboardHeader(
            userName: userName,
            onUploadPressed: onUploadPressed,
            onCreatePressed: onCreatePressed,
          ),
          Container(height: 1, color: AppTheme.of(context).borderLight),
          // Main content area
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppTheme.spacingXl),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick stats row
                  _buildStatsRow(context),
                  const SizedBox(height: AppTheme.spacingXxl),
                  // Recommended sections
                  RecommendedSection(
                    categories: categories,
                    recentScreenshots: recentScreenshots,
                    onScreenshotTap: onScreenshotTap,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsRow(BuildContext context) {
    return Row(
      children: [
        _StatCard(
          icon: CupertinoIcons.photo_on_rectangle,
          label: 'Total Screenshots',
          value: totalScreenshots.toString(),
          color: AppTheme.of(context).primaryOrange,
        ),
        const SizedBox(width: AppTheme.spacingLg),
        _StatCard(
          icon: CupertinoIcons.heart_fill,
          label: 'Favorites',
          value: favoriteCount.toString(),
          color: AppTheme.of(context).error,
        ),
        const SizedBox(width: AppTheme.spacingLg),
        _StatCard(
          icon: CupertinoIcons.folder_fill,
          label: 'Categories',
          value: categoryCount.toString(),
          color: AppTheme.of(context).info,
        ),
        const SizedBox(width: AppTheme.spacingLg),
        _StatCard(
          icon: CupertinoIcons.tag_fill,
          label: 'Tags',
          value: tagCount.toString(),
          color: AppTheme.of(context).success,
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
        decoration: BoxDecoration(
          color: AppTheme.of(context).backgroundCard,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: Border.all(color: AppTheme.of(context).borderLight),
          boxShadow: AppTheme.cardShadow(context),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(AppTheme.spacingSm),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
              ),
              child: Icon(icon, size: 20, color: color),
            ),
            const SizedBox(width: AppTheme.spacingMd),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(value, style: AppTheme.headingMedium(context)),
                Text(label, style: AppTheme.bodySmall(context)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
