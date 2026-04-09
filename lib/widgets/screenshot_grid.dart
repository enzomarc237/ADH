import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/screenshot.dart';
import 'screenshot_grid_item.dart';

class ScreenshotGrid extends ConsumerWidget {
  final List<Screenshot> screenshots;
  final Function(Screenshot) onTap;
  final Function(Screenshot)? onFavorite;
  final VoidCallback? onDelete;
  final Set<String>? selectedIds;
  final Function(Set<String>)? onSelectionChanged;

  const ScreenshotGrid({
    super.key,
    required this.screenshots,
    required this.onTap,
    this.onFavorite,
    this.onDelete,
    this.selectedIds,
    this.onSelectionChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (screenshots.isEmpty) {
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

    return MasonryGridView.count(
      crossAxisCount: columns,
      mainAxisSpacing: 24,
      crossAxisSpacing: 24,
      padding: const EdgeInsets.all(24),
      itemCount: screenshots.length,
      itemBuilder: (context, index) {
        if (index < 0 || index >= screenshots.length) {
          return const SizedBox.shrink();
        }

        try {
          final screenshot = screenshots[index];

          // Validate screenshot has required fields
          if (screenshot.id.isEmpty || screenshot.imagePath.isEmpty) {
            return const SizedBox.shrink();
          }

          final isSelected = selectedIds?.contains(screenshot.id) ?? false;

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
    );
  }

  Widget _buildGridItem({
    required BuildContext context,
    required Screenshot screenshot,
    required bool isSelected,
  }) {
    return ScreenshotGridItem(
      screenshot: screenshot,
      onTap: () => onTap(screenshot),
      onFavorite: onFavorite != null ? () => onFavorite!(screenshot) : null,
      onDelete: onDelete,
      isSelected: isSelected,
      onSelectionChanged: onSelectionChanged != null
          ? () {
              final newSelection = Set<String>.from(selectedIds ?? {});
              if (isSelected) {
                newSelection.remove(screenshot.id);
              } else {
                newSelection.add(screenshot.id);
              }
              onSelectionChanged?.call(newSelection);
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
