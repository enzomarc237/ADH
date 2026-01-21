import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_card.dart';

/// List view item with thumbnail and details
class AppListViewItem<T> extends StatelessWidget {
  final String thumbnail;
  final String title;
  final String subtitle;
  final String? description;
  final T data;
  final VoidCallback? onTap;
  final bool selected;
  final VoidCallback? onSelectionChanged;

  const AppListViewItem({
    Key? key,
    required this.thumbnail,
    required this.title,
    required this.subtitle,
    this.description,
    required this.data,
    this.onTap,
    this.selected = false,
    this.onSelectionChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return AppCard(
      interactive: true,
      onTap: onTap,
      padding: EdgeInsets.zero,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: selected
              ? colors.primaryAccent.withValues(alpha: 0.12)
              : null,
          border: selected
              ? Border.all(color: colors.primaryAccent, width: 2)
              : null,
          borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
        ),
        child: Row(
          children: [
            // Thumbnail
            Container(
              width: 120,
              height: 120,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(AppTheme.radiusLarge),
                  bottomLeft: Radius.circular(AppTheme.radiusLarge),
                ),
              ),
              child: Image.network(
                thumbnail,
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    color: colors.accentedLayer,
                    child: Icon(Icons.image_not_supported,
                        color: colors.textTertiary),
                  );
                },
              ),
            ),
            // Details
            Expanded(
              child: Padding(
                padding: EdgeInsets.all(AppTheme.spacingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          title,
                          style: AppTheme.heading4(context),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: AppTheme.spacingXs),
                        Text(
                          subtitle,
                          style: AppTheme.bodySmall(
                            context,
                            color: colors.textSecondary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (description != null) ...[
                          SizedBox(height: AppTheme.spacingXs),
                          Text(
                            description!,
                            style: AppTheme.bodySmall(
                              context,
                              color: colors.textTertiary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                    Row(
                      children: [
                        // Status indicator (can be customized)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: colors.success,
                          ),
                        ),
                        SizedBox(width: AppTheme.spacingSm),
                        Text(
                          'Ready',
                          style: AppTheme.caption(
                            context,
                            color: colors.success,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            // Selection checkbox
            Padding(
              padding: EdgeInsets.all(AppTheme.spacingMd),
              child: GestureDetector(
                onTap: onSelectionChanged,
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: selected
                          ? colors.primaryAccent
                          : colors.borderLight,
                      width: 2,
                    ),
                    color: selected ? colors.primaryAccent : Colors.transparent,
                  ),
                  child: selected
                      ? Icon(
                          Icons.check,
                          size: 12,
                          color: Colors.white,
                        )
                      : null,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
