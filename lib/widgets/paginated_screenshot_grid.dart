import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:provider/provider.dart';
import '../models/screenshot.dart';
import '../providers/screenshot_provider.dart';
import 'screenshot_grid_item.dart';

class PaginatedScreenshotGrid extends ConsumerStatefulWidget {
  final List<Screenshot> screenshots;
  final Function(Screenshot) onTap;
  final Function(Screenshot)? onFavorite;
  final VoidCallback? onDelete;
  final Set<String>? selectedIds;
  final Function(Set<String>)? onSelectionChanged;
  final bool isLoading;
  final bool hasMorePages;

  const PaginatedScreenshotGrid({
    super.key,
    required this.screenshots,
    required this.onTap,
    this.onFavorite,
    this.onDelete,
    this.selectedIds,
    this.onSelectionChanged,
    required this.isLoading,
    required this.hasMorePages,
  });

  @override
  ConsumerState<PaginatedScreenshotGrid> createState() =>
      _PaginatedScreenshotGridState();
}

class _PaginatedScreenshotGridState
    extends ConsumerState<PaginatedScreenshotGrid> {
  late ScrollController _scrollController;
  static const double _scrollThreshold = 500.0;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;

    if (maxScroll - currentScroll < _scrollThreshold &&
        widget.hasMorePages &&
        !widget.isLoading) {
      context.read<ScreenshotProvider>().loadMoreScreenshots();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.screenshots.isEmpty && !widget.isLoading) {
      return const SizedBox.shrink();
    }

    final screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth <= 0) {
      return const SizedBox.shrink();
    }

    final columns = _calculateColumns(screenWidth);
    if (columns <= 0) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: [
        MasonryGridView.count(
          controller: _scrollController,
          crossAxisCount: columns,
          mainAxisSpacing: 24,
          crossAxisSpacing: 24,
          padding: const EdgeInsets.all(24),
          itemCount: widget.screenshots.length +
              (widget.hasMorePages && widget.isLoading ? 1 : 0),
          itemBuilder: (context, index) {
            // Loading indicator at bottom
            if (index >= widget.screenshots.length) {
              return const Center(
                child: CupertinoActivityIndicator(),
              );
            }

            if (index < 0 || index >= widget.screenshots.length) {
              return const SizedBox.shrink();
            }

            try {
              final screenshot = widget.screenshots[index];

              // Validate screenshot has required fields
              if (screenshot.id.isEmpty || screenshot.imagePath.isEmpty) {
                return const SizedBox.shrink();
              }

              final isSelected =
                  widget.selectedIds?.contains(screenshot.id) ?? false;

              return _buildGridItem(
                context: context,
                screenshot: screenshot,
                isSelected: isSelected,
              );
            } catch (e) {
              debugPrint('Error building grid item at index $index: $e');
              return const SizedBox.shrink();
            }
          },
        ),
        // Show loading indicator at top if first page loading
        if (widget.isLoading && widget.screenshots.isEmpty)
          Container(
            color: CupertinoColors.systemBackground.withValues(alpha: 0.8),
            child: const Center(
              child: CupertinoActivityIndicator(),
            ),
          ),
      ],
    );
  }

  Widget _buildGridItem({
    required BuildContext context,
    required Screenshot screenshot,
    required bool isSelected,
  }) {
    return ScreenshotGridItem(
      screenshot: screenshot,
      onTap: () => widget.onTap(screenshot),
      onFavorite: widget.onFavorite != null
          ? () => widget.onFavorite!(screenshot)
          : null,
      onDelete: widget.onDelete,
      isSelected: isSelected,
      onSelectionChanged: widget.onSelectionChanged != null
          ? () {
              final newSelection = Set<String>.from(widget.selectedIds ?? {});
              if (isSelected) {
                newSelection.remove(screenshot.id);
              } else {
                newSelection.add(screenshot.id);
              }
              widget.onSelectionChanged?.call(newSelection);
            }
          : null,
    );
  }

  /// Calculate responsive column count based on viewport width
  /// <600px: 2 columns
  /// <900px: 3 columns
  /// ≥900px: 4 columns
  int _calculateColumns(double width) {
    if (width < 600) {
      return 2;
    } else if (width < 900) {
      return 3;
    } else {
      return 4;
    }
  }
}
