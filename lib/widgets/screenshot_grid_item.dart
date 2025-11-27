import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screenshot.dart';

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
  ConsumerState<ScreenshotGridItem> createState() =>
      _ScreenshotGridItemState();
}

class _ScreenshotGridItemState extends ConsumerState<ScreenshotGridItem> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    // Validate screenshot data before building
    if (widget.screenshot.id.isEmpty || widget.screenshot.imagePath.isEmpty) {
      return const SizedBox.shrink();
    }

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        onSecondaryTap: widget.onSelectionChanged,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Container(
            constraints: const BoxConstraints(minHeight: 200),
            decoration: BoxDecoration(
              color: widget.isSelected
                  ? CupertinoColors.systemBlue.withValues(alpha: 0.08)
                  : CupertinoColors.systemBackground.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: widget.isSelected
                    ? CupertinoColors.systemBlue
                    : _isHovering
                        ? CupertinoColors.systemBlue.withValues(alpha: 0.3)
                        : CupertinoColors.systemGrey5.withValues(alpha: 0.2),
                width: widget.isSelected ? 2 : 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: CupertinoColors.systemGrey.withValues(
                    alpha: _isHovering ? 0.15 : 0.1,
                  ),
                  blurRadius: _isHovering ? 8 : 4,
                  offset: const Offset(0, 2),
                ),
              ],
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
                          child: _buildImageWidget(widget.screenshot.imagePath),
                        ),
                      ),
                    ),
                    // Hover overlay with quick actions
                    if (_isHovering || widget.isSelected)
                      Container(
                        decoration: BoxDecoration(
                          color: CupertinoColors.black.withValues(alpha: 0.4),
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(8),
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(8),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                                          ? CupertinoColors.systemBlue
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
                              // Favorite button
                              if (widget.onFavorite != null)
                                _QuickActionButton(
                                  icon: CupertinoIcons.heart,
                                  isActive: false,
                                  onTap: widget.onFavorite!,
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
                    // Title
                    Text(
                      widget.screenshot.title ?? 'Untitled',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    // Description
                    if (widget.screenshot.description?.isNotEmpty == true) ...[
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
                    // Metadata row (date)
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        const Icon(
                          CupertinoIcons.calendar,
                          size: 11,
                          color: CupertinoColors.systemGrey,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          _formatDate(widget.screenshot.creationDate),
                          style: const TextStyle(
                            fontSize: 10,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ],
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
                              color: CupertinoColors.systemGrey5,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              tag,
                              style: const TextStyle(
                                fontSize: 10,
                                color: CupertinoColors.systemGrey,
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
      final file = File(imagePath);
      return Image.file(
        file,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        errorBuilder: (context, error, stackTrace) {
          return const Icon(
            CupertinoIcons.photo,
            size: 48,
            color: CupertinoColors.systemGrey,
          );
        },
      );
    } catch (e) {
      return const Icon(
        CupertinoIcons.photo,
        size: 48,
        color: CupertinoColors.systemGrey,
      );
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return 'Today';
    } else if (diff.inDays == 1) {
      return 'Yesterday';
    } else if (diff.inDays < 7) {
      return '${diff.inDays}d ago';
    } else if (diff.inDays < 30) {
      return '${(diff.inDays / 7).floor()}w ago';
    } else {
      return '${date.month}/${date.day}/${date.year}';
    }
  }
}

class _QuickActionButton extends StatefulWidget {
  final IconData icon;
  final bool isActive;
  final VoidCallback onTap;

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
