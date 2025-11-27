import 'package:flutter/cupertino.dart';

class GridErrorView extends StatelessWidget {
  final String title;
  final String message;
  final VoidCallback onRetry;
  final String retryLabel;

  const GridErrorView({
    super.key,
    required this.title,
    required this.message,
    required this.onRetry,
    this.retryLabel = 'Retry',
  });

  /// Database error
  static GridErrorView databaseError(VoidCallback onRetry) {
    return GridErrorView(
      title: 'Database Error',
      message: 'Failed to load screenshots from database',
      onRetry: onRetry,
    );
  }

  /// Network/API error
  static GridErrorView networkError(VoidCallback onRetry) {
    return GridErrorView(
      title: 'Network Error',
      message: 'Failed to sync with server',
      onRetry: onRetry,
    );
  }

  /// Generic error
  static GridErrorView generic(String errorMsg, VoidCallback onRetry) {
    return GridErrorView(
      title: 'Error',
      message: errorMsg,
      onRetry: onRetry,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            CupertinoIcons.exclamationmark_triangle,
            size: 64,
            color: CupertinoColors.systemRed.withValues(alpha: 0.7),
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
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 14,
                color: CupertinoColors.systemGrey,
              ),
            ),
          ),
          const SizedBox(height: 24),
          CupertinoButton.filled(
            onPressed: onRetry,
            child: Text(retryLabel),
          ),
        ],
      ),
    );
  }
}
