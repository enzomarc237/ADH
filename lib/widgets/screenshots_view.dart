import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macos_ui/macos_ui.dart';
import '../providers/screenshot_providers.dart';
import '../providers/screenshot_action_notifier.dart';
import 'screenshot_search_bar.dart';
import 'tag_filter_bar.dart';
import 'grid_keyboard_handler.dart';
import 'screenshot_grid_drop_target.dart';
import 'paginated_screenshot_grid.dart';
import 'selection_toolbar.dart';
import '../theme/app_theme.dart';

/// Wrapper widget that acts as a ConsumerWidget to enable Riverpod provider access
class ScreenshotsView extends ConsumerWidget {
  final VoidCallback onUploadRequested;
  final Function(String screenshotId) onScreenshotSelected;

  const ScreenshotsView({
    super.key,
    required this.onUploadRequested,
    required this.onScreenshotSelected,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Watch filter state from Riverpod
    final screenshotsAsync = ref.watch(filteredScreenshotsProvider);
    final selectedScreenshots = ref.watch(selectedScreenshotsProvider);

    return Container(
      color: AppTheme.of(context).baseBackground,
      child: Column(
        children: [
          // Search bar with real-time filter
          ScreenshotSearchBar(
            onSearchChanged: () {
              // Riverpod handles state updates automatically
            },
          ),
          // Tag filter bar
          // We can use the screenshots data to extract tags/categories if needed,
          // or have specific providers for them.
          // For now, let's assume we have them or keep it simple.
          screenshotsAsync.when(
            data: (screenshots) {
              final allTags =
                  screenshots.expand((s) => s.tags).toSet().toList();
              final allCategories =
                  screenshots.expand((s) => s.categories).toSet().toList();

              if (allTags.isEmpty && allCategories.isEmpty)
                return const SizedBox.shrink();

              return TagFilterBar(
                availableTags: allTags,
                availableCategories: allCategories,
                onFilterChanged: () {
                  // Riverpod handles state updates automatically
                },
              );
            },
            loading: () => const SizedBox.shrink(),
            error: (_, __) => const SizedBox.shrink(),
          ),
          // Selection toolbar (shows when items selected)
          if (selectedScreenshots.isNotEmpty)
            SelectionToolbar(
              onDeleteSelected: () {
                _handleDeleteSelected(
                  context,
                  selectedScreenshots.toList(),
                  ref,
                );
              },
              onFavoriteSelected: () {
                _handleFavoriteSelected(
                  context,
                  selectedScreenshots.toList(),
                  ref,
                );
              },
              onClearSelection: () {
                ref.read(selectedScreenshotsProvider.notifier).state = {};
              },
            ),
          // Grid content
          Expanded(
            child: screenshotsAsync.when(
              data: (screenshots) {
                if (screenshots.isEmpty) {
                  return _buildEmptyState(context);
                }
                return GridKeyboardHandler(
                  onPasteDetected: onUploadRequested,
                  onDeletePressed: () {
                    if (selectedScreenshots.isNotEmpty) {
                      _handleDeleteSelected(
                        context,
                        selectedScreenshots.toList(),
                        ref,
                      );
                    }
                  },
                  onSelectAll: () {
                    ref.read(selectedScreenshotsProvider.notifier).state =
                        screenshots.map((s) => s.id).toSet();
                  },
                  child: ScreenshotGridDropTarget(
                    screenshots: screenshots,
                    onTap: (screenshot) {
                      onScreenshotSelected(screenshot.id);
                    },
                    onFilesDropped: (paths) {
                      _handleFilesDropped(context, ref, paths);
                    },
                    gridBuilder: (context, isDraggingOver) {
                      return PaginatedScreenshotGrid(
                        screenshots: screenshots,
                        selectedIds: selectedScreenshots,
                        isLoading: false, // Handle pagination state if needed
                        hasMorePages:
                            false, // Handle pagination state if needed
                        onTap: (screenshot) {
                          onScreenshotSelected(screenshot.id);
                        },
                        onFavorite: (screenshot) {
                          ref
                              .read(screenshotActionNotifierProvider.notifier)
                              .updateScreenshotFavoriteStatus(
                                  screenshot.id, !screenshot.isFavorite);
                        },
                        onSelectionChanged: (ids) {
                          ref.read(selectedScreenshotsProvider.notifier).state =
                              ids;
                        },
                      );
                    },
                  ),
                );
              },
              loading: () => const Center(child: ProgressCircle()),
              error: (err, stack) => Center(child: Text('Error: $err')),
            ),
          ),
        ],
      ),
    );
  }

  /// Handle file drop imports
  void _handleFilesDropped(
    BuildContext context,
    WidgetRef ref,
    List<String> paths,
  ) {
    if (paths.isEmpty) return;

    // Upload each dropped file
    _uploadDroppedFiles(context, ref, paths);
  }

  /// Upload multiple files from drag and drop
  Future<void> _uploadDroppedFiles(
    BuildContext context,
    WidgetRef ref,
    List<String> paths,
  ) async {
    int successCount = 0;
    int failureCount = 0;

    debugPrint('Starting upload of ${paths.length} dropped files');
    final actionNotifier = ref.read(screenshotActionNotifierProvider.notifier);

    for (final path in paths) {
      try {
        final file = File(path);
        if (!await file.exists()) {
          debugPrint('File does not exist: $path');
          failureCount++;
          continue;
        }

        debugPrint('Uploading file: $path');
        // Upload without metadata - user can edit after
        await actionNotifier.uploadScreenshot(file: file);
        successCount++;
      } catch (e) {
        failureCount++;
        debugPrint('Error uploading dropped file $path: $e');
      }
    }

    debugPrint(
        'Upload complete. Success: $successCount, Failure: $failureCount');
    if (context.mounted) {
      final message = failureCount == 0
          ? 'Imported $successCount file(s)'
          : 'Imported $successCount, failed to import $failureCount';

      showMacosAlertDialog(
        context: context,
        builder: (context) => MacosAlertDialog(
          appIcon: const MacosIcon(CupertinoIcons.checkmark_circle),
          title: const Text('Import Complete'),
          message: Text(message),
          primaryButton: PushButton(
            controlSize: ControlSize.large,
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK'),
          ),
        ),
      );
    }
  }

  /// Handle batch favorite
  void _handleFavoriteSelected(
    BuildContext context,
    List<String> ids,
    WidgetRef ref,
  ) async {
    try {
      final actionNotifier =
          ref.read(screenshotActionNotifierProvider.notifier);

      for (final id in ids) {
        await actionNotifier.updateScreenshotFavoriteStatus(id, true);
      }

      ref.read(selectedScreenshotsProvider.notifier).state = {};

      if (context.mounted) {
        showMacosAlertDialog(
          context: context,
          builder: (context) => MacosAlertDialog(
            appIcon: const MacosIcon(CupertinoIcons.heart_fill),
            title: const Text('Added to Favorites'),
            message: Text('${ids.length} screenshot(s) added to favorites'),
            primaryButton: PushButton(
              controlSize: ControlSize.large,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'Failed to favorite: $e');
      }
    }
  }

  /// Handle batch delete
  void _handleDeleteSelected(
    BuildContext context,
    List<String> ids,
    WidgetRef ref,
  ) {
    // Show confirmation dialog
    showMacosAlertDialog(
      context: context,
      builder: (context) => MacosAlertDialog(
        appIcon: const MacosIcon(CupertinoIcons.trash),
        title: const Text('Delete Screenshots'),
        message:
            Text('Delete ${ids.length} screenshot(s)? This cannot be undone.'),
        primaryButton: PushButton(
          controlSize: ControlSize.large,
          onPressed: () async {
            Navigator.of(context).pop();
            try {
              // We need a batch delete in action notifier, but for now loop
              final repository = ref.read(screenshotRepositoryProvider);
              final storage = ref.read(fileStorageServiceProvider);

              for (final id in ids) {
                final screenshot = await repository.getScreenshotById(id);
                if (screenshot != null) {
                  await storage.deleteImage(screenshot.imagePath);
                  await repository.deleteScreenshot(id);
                }
              }

              ref.invalidate(screenshotsProvider);
              ref.invalidate(filteredScreenshotsProvider);
              ref.read(selectedScreenshotsProvider.notifier).state = {};
            } catch (e) {
              if (context.mounted) {
                _showErrorDialog(context, 'Failed to delete: $e');
              }
            }
          },
          child: const Text('Delete'),
        ),
        secondaryButton: PushButton(
          controlSize: ControlSize.large,
          secondary: true,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ),
    );
  }

  /// Show error dialog
  void _showErrorDialog(BuildContext context, String message) {
    showMacosAlertDialog(
      context: context,
      builder: (context) => MacosAlertDialog(
        appIcon: const MacosIcon(CupertinoIcons.xmark_circle),
        title: const Text('Error'),
        message: Text(message),
        primaryButton: PushButton(
          controlSize: ControlSize.large,
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('OK'),
        ),
      ),
    );
  }

  /// Build empty state widget
  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          MacosIcon(
            CupertinoIcons.photo_on_rectangle,
            size: 64,
            color: AppTheme.of(context).textTertiary,
          ),
          SizedBox(height: AppTheme.spacingLg),
          Text(
            'No screenshots yet',
            style: AppTheme.headingMedium(context),
          ),
          SizedBox(height: AppTheme.spacingSm),
          Text(
            'Upload your first design screenshot to get started',
            style: AppTheme.bodyMedium(context),
          ),
          SizedBox(height: AppTheme.spacingLg),
          PushButton(
            controlSize: ControlSize.large,
            onPressed: onUploadRequested,
            child: const Text('Upload Screenshot'),
          ),
        ],
      ),
    );
  }
}
