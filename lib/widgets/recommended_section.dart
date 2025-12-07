import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';
import '../models/screenshot.dart';
import 'folder_card.dart';
import 'screenshot_grid_item.dart';

/// Recommended sections showing folders and recent files
/// Matches the reference design with horizontal folder scroll and file grid
class RecommendedSection extends StatelessWidget {
  final List<String> categories;
  final List<Screenshot> recentScreenshots;
  final VoidCallback? onCategoryTap;
  final Function(Screenshot)? onScreenshotTap;

  const RecommendedSection({
    super.key,
    required this.categories,
    required this.recentScreenshots,
    this.onCategoryTap,
    this.onScreenshotTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingLg),
      decoration: BoxDecoration(
        color: AppTheme.of(context).backgroundCard,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Recommended Folder section
          _buildSectionHeader(context, 'Recommended Folder'),
          const SizedBox(height: AppTheme.spacingMd),
          _buildFolderRow(context),
          const SizedBox(height: AppTheme.spacingXxl),
          // Recommended File section
          _buildSectionHeader(context, 'Recommended File'),
          const SizedBox(height: AppTheme.spacingMd),
          _buildFileGrid(context),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(BuildContext context, String title) {
    return Row(
      children: [
        Container(
          width: 4,
          height: 20,
          decoration: BoxDecoration(
            color: AppTheme.of(context).primaryOrange,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: AppTheme.spacingSm),
        Text(title, style: AppTheme.headingSmall(context)),
      ],
    );
  }

  Widget _buildFolderRow(BuildContext context) {
    if (categories.isEmpty) {
      return _buildEmptyState(context, 'No categories yet');
    }

    // Create folder cards for each category
    final folderCards = categories.take(5).map((category) {
      return Padding(
        padding: const EdgeInsets.only(right: AppTheme.spacingMd),
        child: FolderCard(
          title: category,
          subtitle: 'My Files',
          onTap: onCategoryTap,
          onMorePressed: () {},
        ),
      );
    }).toList();

    return SizedBox(
      height: 60,
      child: ListView(
        scrollDirection: Axis.horizontal,
        children: folderCards,
      ),
    );
  }

  Widget _buildFileGrid(BuildContext context) {
    if (recentScreenshots.isEmpty) {
      return _buildEmptyState(context, 'No recent files');
    }

    // Show up to 4 recent screenshots in a grid
    final displayScreenshots = recentScreenshots.take(4).toList();

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 4,
        mainAxisSpacing: AppTheme.spacingLg,
        crossAxisSpacing: AppTheme.spacingLg,
        childAspectRatio: 0.85,
      ),
      itemCount: displayScreenshots.length,
      itemBuilder: (context, index) {
        final screenshot = displayScreenshots[index];
        return ScreenshotGridItem(
          screenshot: screenshot,
          onTap: () => onScreenshotTap?.call(screenshot),
        );
      },
    );
  }

  Widget _buildEmptyState(BuildContext context, String message) {
    return Container(
      height: 80,
      decoration: BoxDecoration(
        color: AppTheme.of(context).backgroundLight,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: Center(
        child: Text(message, style: AppTheme.bodyMedium(context)),
      ),
    );
  }
}
