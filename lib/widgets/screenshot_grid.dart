import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import '../models/screenshot.dart';
import 'screenshot_grid_item.dart';

class ScreenshotGrid extends ConsumerWidget {
  final List<Screenshot> screenshots;
  final Function(Screenshot) onTap;
  final VoidCallback? onFavorite;
  final VoidCallback? onDelete;

  const ScreenshotGrid({
    super.key,
    required this.screenshots,
    required this.onTap,
    this.onFavorite,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final columns = _calculateColumns(MediaQuery.of(context).size.width);

    return MasonryGridView.count(
      crossAxisCount: columns,
      mainAxisSpacing: 24,
      crossAxisSpacing: 24,
      padding: const EdgeInsets.all(24),
      itemCount: screenshots.length,
      itemBuilder: (context, index) {
        final screenshot = screenshots[index];
        return ScreenshotGridItem(
          screenshot: screenshot,
          onTap: () => onTap(screenshot),
          onFavorite: onFavorite,
          onDelete: onDelete,
        );
      },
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
