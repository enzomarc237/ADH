import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:provider/provider.dart';
import '../models/screenshot.dart';
import '../providers/screenshot_provider.dart';
import '../providers/screenshot_providers.dart';
import 'screenshot_search_bar.dart';
import 'tag_filter_bar.dart';
import 'grid_keyboard_handler.dart';
import 'screenshot_grid_drop_target.dart';
import 'paginated_screenshot_grid.dart';
import 'selection_toolbar.dart';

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
    // Watch the old provider from the Provider package via context
    final screenshotProvider = context.watch<ScreenshotProvider>();

    // Watch filter state from Riverpod
    final searchQuery = ref.watch(searchQueryProvider);
    final selectedTags = ref.watch(selectedTagsProvider);
    final showFavoritesOnly = ref.watch(showFavoritesOnlyProvider);
    final selectedScreenshots = ref.watch(selectedScreenshotsProvider);

    // Get filtered screenshots based on current filter state
    final filteredScreenshots = _getFilteredScreenshots(
      screenshotProvider.screenshots,
      searchQuery,
      selectedTags,
      showFavoritesOnly,
    );

    return Column(
      children: [
        // Search bar with real-time filter
        ScreenshotSearchBar(
          onSearchChanged: () {
            // Riverpod handles state updates automatically
          },
        ),
        // Tag filter bar
        if (screenshotProvider.tags.isNotEmpty)
          TagFilterBar(
            availableTags: screenshotProvider.tags,
            availableCategories: screenshotProvider.categories,
            onFilterChanged: () {
              // Riverpod handles state updates automatically
            },
          ),
        // Selection toolbar (shows when items selected)
        if (selectedScreenshots.isNotEmpty)
          SelectionToolbar(
            onDeleteSelected: () {
              _handleDeleteSelected(
                context,
                screenshotProvider,
                selectedScreenshots.toList(),
                ref,
              );
            },
            onFavoriteSelected: () {
              _handleFavoriteSelected(
                context,
                screenshotProvider,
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
          child: screenshotProvider.isLoading
              ? const Center(child: ProgressCircle())
              : filteredScreenshots.isEmpty
                  ? _buildEmptyState(context)
                  : GridKeyboardHandler(
                      onPasteDetected: onUploadRequested,
                      onDeletePressed: () {
                        if (selectedScreenshots.isNotEmpty) {
                          _handleDeleteSelected(
                            context,
                            screenshotProvider,
                            selectedScreenshots.toList(),
                            ref,
                          );
                        }
                      },
                      onSelectAll: () {
                        ref.read(selectedScreenshotsProvider.notifier).state =
                            filteredScreenshots.map((s) => s.id).toSet();
                      },
                      child: ScreenshotGridDropTarget(
                        screenshots: filteredScreenshots,
                        onTap: (screenshot) {
                          onScreenshotSelected(screenshot.id);
                        },
                        onFilesDropped: (paths) {
                          _handleFilesDropped(context, screenshotProvider, paths);
                        },
                        gridBuilder: (context, isDraggingOver) {
                            return PaginatedScreenshotGrid(
                              screenshots: filteredScreenshots,
                              selectedIds: selectedScreenshots,
                              isLoading: screenshotProvider.isLoading,
                              hasMorePages: screenshotProvider.hasMorePages,
                              onTap: (screenshot) {
                                onScreenshotSelected(screenshot.id);
                              },
                              onSelectionChanged: (ids) {
                                ref.read(selectedScreenshotsProvider.notifier).state =
                                    ids;
                              },
                            );
                          },
                      ),
                    ),
        ),
      ],
    );
  }

  /// Filter screenshots based on current filter state
  List<Screenshot> _getFilteredScreenshots(
    List<Screenshot> screenshots,
    String searchQuery,
    List<String> selectedTags,
    bool showFavoritesOnly,
  ) {
    return screenshots.where((screenshot) {
      // Filter by favorites
      if (showFavoritesOnly && !screenshot.isFavorite) {
        return false;
      }

      // Filter by search query
      if (searchQuery.isNotEmpty) {
        final query = searchQuery.toLowerCase();
        final title = screenshot.title?.toLowerCase() ?? '';
        final description = screenshot.description?.toLowerCase() ?? '';
        if (!title.contains(query) && !description.contains(query)) {
          return false;
        }
      }

      // Filter by tags (must have at least one selected tag)
      if (selectedTags.isNotEmpty) {
        final hasTag =
            selectedTags.any((tag) => screenshot.tags.contains(tag));
        if (!hasTag) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  /// Handle file drop imports
  void _handleFilesDropped(
    BuildContext context,
    ScreenshotProvider provider,
    List<String> paths,
  ) {
    if (paths.isEmpty) return;

    // Upload each dropped file
    _uploadDroppedFiles(context, provider, paths);
  }

  /// Upload multiple files from drag and drop
  Future<void> _uploadDroppedFiles(
    BuildContext context,
    ScreenshotProvider provider,
    List<String> paths,
  ) async {
    int successCount = 0;
    int failureCount = 0;

    for (final path in paths) {
      try {
        final file = File(path);
        if (!await file.exists()) {
          failureCount++;
          continue;
        }

        // Upload without metadata - user can edit after
        await provider.uploadScreenshot(file);
        successCount++;
      } catch (e) {
        failureCount++;
        debugPrint('Error uploading dropped file $path: $e');
      }
    }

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
    ScreenshotProvider provider,
    List<String> ids,
    WidgetRef ref,
  ) async {
    try {
      await provider.favoriteScreenshots(ids, true);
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
    ScreenshotProvider provider,
    List<String> ids,
    WidgetRef ref,
  ) {
    // Show confirmation dialog
    showMacosAlertDialog(
      context: context,
      builder: (context) => MacosAlertDialog(
        appIcon: const MacosIcon(CupertinoIcons.trash),
        title: const Text('Delete Screenshots'),
        message: Text('Delete ${ids.length} screenshot(s)? This cannot be undone.'),
        primaryButton: PushButton(
          controlSize: ControlSize.large,
          onPressed: () async {
            Navigator.of(context).pop();
            try {
              await provider.deleteScreenshots(ids);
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
          const MacosIcon(
            CupertinoIcons.photo_on_rectangle,
            size: 64,
            color: CupertinoColors.systemGrey,
          ),
          const SizedBox(height: 16),
          const Text(
            'No screenshots yet',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text('Upload your first design screenshot to get started'),
          const SizedBox(height: 16),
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
