import 'package:flutter/cupertino.dart';

class GridEmptyState extends StatelessWidget {
  final String title;
  final String description;
  final IconData icon;
  final VoidCallback? onRetry;
  final String? retryLabel;

  const GridEmptyState({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    this.onRetry,
    this.retryLabel,
  });

  /// Default empty state - no screenshots
  static GridEmptyState defaultEmpty() {
    return GridEmptyState(
      title: 'No screenshots yet',
      description: 'Import or drag & drop images to get started',
      icon: CupertinoIcons.photo,
    );
  }

  /// Empty state for search results
  static GridEmptyState noSearchResults(String query) {
    return GridEmptyState(
      title: 'No results for "$query"',
      description: 'Try adjusting your search terms',
      icon: CupertinoIcons.search,
    );
  }

  /// Empty state when filters return no results
  static GridEmptyState noFilterResults() {
    return GridEmptyState(
      title: 'No matching screenshots',
      description: 'Try clearing some filters',
      icon: CupertinoIcons.eye_slash,
    );
  }

  /// Empty state for category view
  static GridEmptyState emptyCategoryEmpty(String categoryName) {
    return GridEmptyState(
      title: 'No screenshots in "$categoryName"',
      description: 'Add screenshots to this category',
      icon: CupertinoIcons.folder,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 64,
            color: CupertinoColors.systemGrey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 24),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.systemGrey,
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            width: 300,
            child: Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: CupertinoColors.systemGrey,
              ),
            ),
          ),
          if (onRetry != null) ...[
            const SizedBox(height: 24),
            CupertinoButton.filled(
              onPressed: onRetry,
              child: Text(retryLabel ?? 'Try again'),
            ),
          ],
        ],
      ),
    );
  }
}
