import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter/cupertino.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:file_picker/file_picker.dart';
import 'package:ai_design_inspiration_hub/models/screenshot.dart';
import 'package:ai_design_inspiration_hub/providers/screenshot_action_notifier.dart';
import 'package:ai_design_inspiration_hub/providers/mcp_server_notifier.dart';
import 'package:ai_design_inspiration_hub/providers/screenshot_providers.dart';
import 'screenshot_detail_screen.dart';
import 'settings_screen.dart';
import 'package:ai_design_inspiration_hub/widgets/paginated_screenshot_grid.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AsyncValue<List<Screenshot>> screenshotsAsyncValue =
        ref.watch(filteredScreenshotsProvider);
    final tagsAsync = ref.watch(allTagsProvider);
    final categoriesAsync = ref.watch(allCategoriesProvider);

    final categories = categoriesAsync.value ?? [];
    final tags = tagsAsync.value ?? [];

    // Build Sidebar Items
    final List<SidebarItem> sidebarItems = [
      const SidebarItem(
        leading: MacosIcon(CupertinoIcons.photo_on_rectangle),
        label: Text('All Screenshots'),
      ),
      const SidebarItem(
        leading: MacosIcon(CupertinoIcons.heart),
        label: Text('Favorites'),
      ),

      // Categories Section
      const SidebarItem(
        leading: MacosIcon(CupertinoIcons.folder),
        label: Text('CATEGORIES',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
      ),
    ];

    final int categoryHeaderIndex = 2;
    int categoryStartIndex = 3;

    if (categories.isEmpty) {
      sidebarItems.add(const SidebarItem(
        leading: SizedBox.shrink(),
        label: Text('No categories',
            style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
      ));
      categoryStartIndex = -1; // Not selectable
    } else {
      sidebarItems.addAll(categories.map((cat) => SidebarItem(
            leading: const MacosIcon(CupertinoIcons.folder),
            label: Text(cat),
          )));
    }

    // Tags Section
    final int tagHeaderIndex = sidebarItems.length;
    sidebarItems.add(const SidebarItem(
      leading: MacosIcon(CupertinoIcons.tag),
      label: Text('TAGS',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 10)),
    ));

    int tagStartIndex = sidebarItems.length;
    if (tags.isEmpty) {
      sidebarItems.add(const SidebarItem(
        leading: SizedBox.shrink(),
        label: Text('No tags',
            style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
      ));
      tagStartIndex = -1; // Not selectable
    } else {
      sidebarItems.addAll(tags.map((tag) => SidebarItem(
            leading: const MacosIcon(CupertinoIcons.tag),
            label: Text(tag),
          )));
    }

    // Settings
    final int settingsIndex = sidebarItems.length;
    sidebarItems.add(const SidebarItem(
      leading: MacosIcon(CupertinoIcons.settings),
      label: Text('Settings'),
    ));

    // Ensure _selectedIndex is within bounds
    if (_selectedIndex >= sidebarItems.length) {
      _selectedIndex = 0;
    }

    return MacosWindow(
      sidebar: Sidebar(
        minWidth: 200,
        builder: (context, scrollController) {
          return SidebarItems(
            currentIndex: _selectedIndex,
            onChanged: (index) {
              // Skip headers and "No items" placeholders
              if (index == categoryHeaderIndex) return;
              if (index == tagHeaderIndex) return;
              if (categories.isEmpty && index == 3) return;
              if (tags.isEmpty && index == tagHeaderIndex + 1) return;

              setState(() {
                _selectedIndex = index;
              });

              // Handle Filtering
              if (index == 0) {
                ref.read(showFavoritesOnlyProvider.notifier).state = false;
                ref.read(selectedCategoryIdProvider.notifier).state = null;
                ref.read(selectedTagsProvider.notifier).state = [];
              } else if (index == 1) {
                ref.read(showFavoritesOnlyProvider.notifier).state = true;
                ref.read(selectedCategoryIdProvider.notifier).state = null;
                ref.read(selectedTagsProvider.notifier).state = [];
              } else if (categoryStartIndex != -1 &&
                  index >= categoryStartIndex &&
                  index < categoryStartIndex + categories.length) {
                final category = categories[index - categoryStartIndex];
                ref.read(showFavoritesOnlyProvider.notifier).state = false;
                ref.read(selectedCategoryIdProvider.notifier).state = category;
                ref.read(selectedTagsProvider.notifier).state = [];
              } else if (tagStartIndex != -1 &&
                  index >= tagStartIndex &&
                  index < tagStartIndex + tags.length) {
                final tag = tags[index - tagStartIndex];
                ref.read(showFavoritesOnlyProvider.notifier).state = false;
                ref.read(selectedCategoryIdProvider.notifier).state = null;
                ref.read(selectedTagsProvider.notifier).state = [tag];
              }
            },
            items: sidebarItems,
          );
        },
        bottom: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Consumer(
            builder: (context, ref, child) {
              final mcpServerStatus = ref.watch(mcpServerNotifierProvider);
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'MCP Server',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: mcpServerStatus.isLoading
                              ? CupertinoColors.systemGrey
                              : (mcpServerStatus.value ?? false)
                                  ? CupertinoColors.systemGreen
                                  : CupertinoColors.systemRed,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        mcpServerStatus.isLoading
                            ? 'Loading...'
                            : (mcpServerStatus.value ?? false)
                                ? 'Running'
                                : 'Stopped',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
      ),
      child: _selectedIndex == settingsIndex
          ? const SettingsScreen()
          : _buildScreenshotsView(screenshotsAsyncValue),
    );
  }

  Widget _buildScreenshotsView(
      AsyncValue<List<Screenshot>> screenshotsAsyncValue) {
    return MacosScaffold(
      toolBar: ToolBar(
        title: const Text('AI Design Inspiration Hub'),
        titleWidth: 250,
        actions: [
          ToolBarIconButton(
            label: 'Refresh',
            icon: const MacosIcon(CupertinoIcons.refresh),
            onPressed: () {
              ref.invalidate(screenshotsProvider);
              ref.invalidate(allTagsProvider);
              ref.invalidate(allCategoriesProvider);
            },
            showLabel: true,
          ),
          ToolBarIconButton(
            label: 'Upload',
            icon: const MacosIcon(CupertinoIcons.plus),
            onPressed: () => _showUploadDialog(context),
            showLabel: true,
          ),
          ToolBarIconButton(
            label: 'Export',
            icon: const MacosIcon(CupertinoIcons.arrow_down_doc),
            onPressed: () => _handleExport(context),
            showLabel: true,
          ),
        ],
      ),
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: MacosSearchField(
                    controller: _searchController,
                    placeholder: 'Search screenshots...',
                    onChanged: (value) {
                      ref.read(searchQueryProvider.notifier).state = value;
                    },
                  ),
                ),
                Expanded(
                  child: screenshotsAsyncValue.when(
                    data: (screenshots) {
                      if (screenshots.isEmpty) {
                        return _buildEmptyState();
                      }
                      return PaginatedScreenshotGrid(
                        screenshots: screenshots,
                        onTap: (screenshot) {
                          _navigateToDetail(context, screenshot.id);
                        },
                        onFavorite: (screenshot) {
                          ref
                              .read(screenshotActionNotifierProvider.notifier)
                              .updateScreenshotFavoriteStatus(
                                  screenshot.id, !screenshot.isFavorite);
                        },
                        selectedIds: ref.watch(selectedScreenshotsProvider),
                        onSelectionChanged: (newSelection) {
                          ref.read(selectedScreenshotsProvider.notifier).state =
                              newSelection;
                        },
                        isLoading: false,
                        hasMorePages: false,
                      );
                    },
                    loading: () => const Center(child: ProgressCircle()),
                    error: (error, stack) =>
                        Center(child: Text('Error: $error')),
                  ),
                ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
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
            onPressed: () => _showUploadDialog(context),
            child: const Text('Upload Screenshot'),
          ),
        ],
      ),
    );
  }

  void _showUploadDialog(BuildContext context) {
    showMacosAlertDialog(
      context: context,
      builder: (context) => const UploadDialog(),
    );
  }

  void _navigateToDetail(BuildContext context, String screenshotId) {
    Navigator.of(context).push(
      CupertinoPageRoute(
        builder: (context) =>
            ScreenshotDetailScreen(screenshotId: screenshotId),
      ),
    );
  }

  Future<void> _handleExport(BuildContext context) async {
    final screenshotsAsyncValue = ref.read(filteredScreenshotsProvider);

    List<Screenshot> screenshotsToExport = [];
    screenshotsAsyncValue.whenData((screenshots) {
      screenshotsToExport = screenshots;
    });

    if (screenshotsToExport.isEmpty) {
      if (context.mounted) {
        showMacosAlertDialog(
          context: context,
          builder: (context) => MacosAlertDialog(
            appIcon: const MacosIcon(CupertinoIcons.info),
            title: const Text('No Screenshots'),
            message: const Text('There are no screenshots to export.'),
            primaryButton: PushButton(
              controlSize: ControlSize.large,
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('OK'),
            ),
          ),
        );
      }
      return;
    }

    final result = await FilePicker.platform.saveFile(
      dialogTitle: 'Export Screenshots',
      fileName: 'design_inspiration_export.json',
      type: FileType.custom,
      allowedExtensions: ['json'],
    );

    if (result != null) {
      try {
        if (context.mounted) {
          showMacosAlertDialog(
            context: context,
            builder: (context) => MacosAlertDialog(
              appIcon: const MacosIcon(CupertinoIcons.checkmark_circle),
              title: const Text('Export Successful'),
              message: Text(
                  'Exported ${screenshotsToExport.length} screenshots to $result'),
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
          showMacosAlertDialog(
            context: context,
            builder: (context) => MacosAlertDialog(
              appIcon: const MacosIcon(CupertinoIcons.xmark_circle),
              title: const Text('Export Failed'),
              message: Text('Failed to export: $e'),
              primaryButton: PushButton(
                controlSize: ControlSize.large,
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ),
          );
        }
      }
    }
  }
}

class UploadDialog extends ConsumerStatefulWidget {
  const UploadDialog({super.key});

  @override
  ConsumerState<UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends ConsumerState<UploadDialog> {
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _tagsController = TextEditingController();
  final _categoriesController = TextEditingController();
  final _sourceUrlController = TextEditingController();
  bool _isUploading = false;

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _tagsController.dispose();
    _categoriesController.dispose();
    _sourceUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MacosAlertDialog(
      appIcon: const MacosIcon(CupertinoIcons.cloud_upload),
      title: const Text('Upload Screenshot'),
      message: SizedBox(
        width: 400,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            MacosTextField(
              controller: _titleController,
              placeholder: 'Title',
            ),
            const SizedBox(height: 12),
            MacosTextField(
              controller: _descriptionController,
              placeholder: 'Description',
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            MacosTextField(
              controller: _tagsController,
              placeholder: 'Tags (comma-separated)',
            ),
            const SizedBox(height: 12),
            MacosTextField(
              controller: _categoriesController,
              placeholder: 'Categories (comma-separated)',
            ),
            const SizedBox(height: 12),
            MacosTextField(
              controller: _sourceUrlController,
              placeholder: 'Source URL (optional)',
            ),
          ],
        ),
      ),
      primaryButton: PushButton(
        controlSize: ControlSize.large,
        onPressed: _isUploading ? null : _handleUpload,
        child: _isUploading
            ? const SizedBox(
                width: 16,
                height: 16,
                child: ProgressCircle(),
              )
            : const Text('Upload'),
      ),
      secondaryButton: PushButton(
        controlSize: ControlSize.large,
        secondary: true,
        onPressed: _isUploading ? null : () => Navigator.of(context).pop(),
        child: const Text('Cancel'),
      ),
    );
  }

  Future<void> _handleUpload() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.image,
      allowMultiple: false,
    );

    if (result != null && result.files.single.path != null) {
      setState(() => _isUploading = true);

      try {
        final file = File(result.files.single.path!);
        final screenshotActions =
            ref.read(screenshotActionNotifierProvider.notifier);

        final tags = _tagsController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        final categories = _categoriesController.text
            .split(',')
            .map((e) => e.trim())
            .where((e) => e.isNotEmpty)
            .toList();

        await screenshotActions.uploadScreenshot(
          file: file,
          title: _titleController.text.isEmpty ? null : _titleController.text,
          description: _descriptionController.text.isEmpty
              ? null
              : _descriptionController.text,
          tags: tags,
          categories: categories,
          sourceUrl: _sourceUrlController.text.isEmpty
              ? null
              : _sourceUrlController.text,
        );

        if (mounted) {
          Navigator.of(context).pop();
        }
      } catch (e) {
        if (mounted) {
          showMacosAlertDialog(
            context: context,
            builder: (context) => MacosAlertDialog(
              appIcon: const MacosIcon(CupertinoIcons.xmark_circle),
              title: const Text('Upload Failed'),
              message: Text('Failed to upload: $e'),
              primaryButton: PushButton(
                controlSize: ControlSize.large,
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('OK'),
              ),
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() => _isUploading = false);
        }
      }
    }
  }
}
