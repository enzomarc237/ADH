import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:native_context_menu/native_context_menu.dart';
import '../models/screenshot.dart';
import '../theme/app_theme.dart';
import 'cached_screenshot_image.dart';

class ScreenshotGridItem extends ConsumerStatefulWidget {
  final Screenshot screenshot;
  final VoidCallback onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onDelete;
  final bool isSelected;
  final VoidCallback? onSelectionChanged;

  const ScreenshotGridItem({
    super.key,
    required this.screenshot,
    required this.onTap,
    this.onFavorite,
    this.onDelete,
    this.isSelected = false,
    this.onSelectionChanged,
  });

  @override
  ConsumerState<ScreenshotGridItem> createState() => _ScreenshotGridItemState();
}

class _ScreenshotGridItemState extends ConsumerState<ScreenshotGridItem> {
  bool _isHovering = false;

  Widget _wrapWithNativeContextMenu(Widget child) {
    final callbacksByTitle = <String, VoidCallback>{};
    final menuItems = <MenuItem>[];

    if (widget.onSelectionChanged != null) {
      final title = widget.isSelected ? 'Unselect' : 'Select';
      callbacksByTitle[title] = widget.onSelectionChanged!;
      menuItems.add(MenuItem(title: title));
    }

    if (widget.onFavorite != null) {
      final title = widget.screenshot.isFavorite
          ? 'Remove from Favorites'
          : 'Add to Favorites';
      callbacksByTitle[title] = widget.onFavorite!;
      menuItems.add(MenuItem(title: title));
    }

    if (widget.onDelete != null) {
      const title = 'Delete Screenshot';
      callbacksByTitle[title] = widget.onDelete!;
      menuItems.add(MenuItem(title: title));
    }

    if (menuItems.isEmpty) {
      return child;
    }

    return ContextMenuRegion(
      menuItems: menuItems,
      onItemSelected: (item) => callbacksByTitle[item.title]?.call(),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    // Validate screenshot data before building
    if (widget.screenshot.id.isEmpty || widget.screenshot.imagePath.isEmpty) {
      return const SizedBox.shrink();
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: _wrapWithNativeContextMenu(
        GestureDetector(
          onTap: widget.onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            child: Container(
              constraints: const BoxConstraints(minHeight: 200),
              decoration: BoxDecoration(
                color: widget.isSelected
                    ? AppTheme.of(context).primaryAccent.withValues(alpha: 0.08)
                    : AppTheme.of(context).cardLayerOne,
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                border: Border.all(
                  color: widget.isSelected
                      ? AppTheme.of(context).primaryAccent
                      : _isHovering
                          ? AppTheme.of(context)
                              .primaryAccent
                              .withValues(alpha: 0.3)
                          : AppTheme.of(context).borderLight,
                  width: widget.isSelected ? 2 : 1,
                ),
                boxShadow: _isHovering
                    ? AppTheme.cardShadowHover(context)
                    : AppTheme.cardShadow(context),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Image with overlay actions
                  SizedBox(
                    height: 150,
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                          child: Container(
                            color: CupertinoColors.systemGrey6,
                            child: Center(
                              child: _buildImageWidget(
                                  widget.screenshot.imagePath),
                            ),
                          ),
                        ),
                        // Hover overlay with quick actions
                        if (_isHovering || widget.isSelected)
                          Container(
                            decoration: BoxDecoration(
                              color:
                                  CupertinoColors.black.withValues(alpha: 0.4),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(8),
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(8),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Selection checkbox
                                  if (widget.onSelectionChanged != null)
                                    GestureDetector(
                                      onTap: widget.onSelectionChanged,
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: widget.isSelected
                                              ? AppTheme.of(context)
                                                  .primaryAccent
                                              : CupertinoColors.white
                                                  .withValues(alpha: 0.3),
                                          shape: BoxShape.circle,
                                          border: widget.isSelected
                                              ? null
                                              : Border.all(
                                                  color: CupertinoColors.white,
                                                  width: 2,
                                                ),
                                        ),
                                        child: widget.isSelected
                                            ? const Icon(
                                                CupertinoIcons.checkmark,
                                                size: 12,
                                                color: CupertinoColors.white,
                                              )
                                            : const SizedBox.shrink(),
                                      ),
                                    ),
                                  const Spacer(),
                                  _QuickActionButton(
                                    icon: CupertinoIcons.heart,
                                    isActive: widget.screenshot.isFavorite,
                                    onTap: widget.onFavorite != null
                                        ? widget.onFavorite!
                                        : () {},
                                  ),
                                  const SizedBox(width: 4),
                                  // Delete button
                                  if (widget.onDelete != null)
                                    _QuickActionButton(
                                      icon: CupertinoIcons.trash,
                                      isActive: false,
                                      onTap: widget.onDelete!,
                                    ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  // Card metadata section
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // File type label (orange tag) and menu
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: AppTheme.of(context).primaryAccent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                _getFileTypeLabel(widget.screenshot.imagePath),
                                style: const TextStyle(
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                  color: CupertinoColors.white,
                                ),
                              ),
                            ),
                            const Spacer(),
                            // 3-dot menu
                            GestureDetector(
                              onTap: () {},
                              child: Icon(
                                CupertinoIcons.ellipsis_vertical,
                                size: 16,
                                color: AppTheme.of(context).textTertiary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Title
                        Text(
                          widget.screenshot.title ?? 'Untitled',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                            color: AppTheme.of(context).textPrimary,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        // Description
                        if (widget.screenshot.description?.isNotEmpty ==
                            true) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.screenshot.description ?? '',
                            style: const TextStyle(
                              fontSize: 12,
                              color: CupertinoColors.systemGrey,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        // Metadata row (date) - "You opened it - 23 Apr 2025" format
                        const SizedBox(height: 6),
                        Text(
                          'You opened it - ${_formatDateFull(widget.screenshot.creationDate)}',
                          style: AppTheme.bodySmall(context),
                        ),
                        // Tags
                        if (widget.screenshot.tags.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 4,
                            runSpacing: 4,
                            children: widget.screenshot.tags.take(3).map((tag) {
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.of(context).baseBackground,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  tag,
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: AppTheme.of(context).textTertiary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageWidget(String? imagePath) {
    if (imagePath == null || imagePath.isEmpty) {
      return const Icon(
        CupertinoIcons.photo,
        size: 48,
        color: CupertinoColors.systemGrey,
      );
    }

    try {
      return CachedScreenshotImage(
        imagePath: imagePath,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    } catch (e) {
      return const Icon(
        CupertinoIcons.photo,
        size: 48,
        color: CupertinoColors.systemGrey,
      );
    }
  }

  String _getFileTypeLabel(String imagePath) {
    final extension = imagePath.split('.').last.toUpperCase();
    final name = imagePath.split('/').last;
    if (name.length > 12) {
      return '${name.substring(0, 8)}...$extension';
    }
    return name.toUpperCase();
  }

  String _formatDateFull(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec'
    ];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }
}

class _QuickActionButton extends StatefulWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback? onTap;

  const _QuickActionButton({
    required this.icon,
    required this.isActive,
    required this.onTap,
  });

  @override
  State<_QuickActionButton> createState() => _QuickActionButtonState();
}

class _QuickActionButtonState extends State<_QuickActionButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: _isHovering
                ? CupertinoColors.white.withValues(alpha: 0.3)
                : CupertinoColors.white.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            widget.icon,
            size: 16,
            color: widget.isActive
                ? CupertinoColors.systemRed
                : CupertinoColors.white,
          ),
        ),
      ),
    );
  }
}
