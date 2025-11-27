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
import 'screenshot_grid.dart';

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
                          return ScreenshotGrid(
                            screenshots: filteredScreenshots,
                            selectedIds: selectedScreenshots,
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
    // TODO: Implement file import handling
    // For now, just show a message
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Dropped ${paths.length} file(s)')),
    );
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
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('Failed to delete: $e')),
                );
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
