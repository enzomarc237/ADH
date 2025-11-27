import 'dart:io';
import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:provider/provider.dart';
import 'package:file_picker/file_picker.dart';
import '../providers/screenshot_provider.dart';
import '../services/mcp_server_service.dart';
import 'screenshot_detail_screen.dart';
import 'settings_screen.dart';
import '../widgets/screenshot_grid.dart';
import '../widgets/screenshot_search_bar.dart';
import '../widgets/tag_filter_bar.dart';
import '../widgets/grid_keyboard_handler.dart';
import '../widgets/screenshot_grid_drop_target.dart';

class AppSidebarItem {
  final String label;
  final IconData? icon;
  final bool isHeader;
  final Widget view;

  const AppSidebarItem({
    required this.label,
    this.icon,
    this.isHeader = false,
    this.view = const Placeholder(),
  });
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenshotProvider = context.watch<ScreenshotProvider>();
    final mcpServer = context.read<McpServerService>();

    final sidebarItems = _buildSidebarItems(screenshotProvider);

    return ProviderScope(
      child: _buildScaffold(sidebarItems, screenshotProvider, mcpServer),
    );
  }

  Widget _buildScaffold(
    List<AppSidebarItem> sidebarItems,
    ScreenshotProvider screenshotProvider,
    McpServerService mcpServer,
  ) {

    return MacosScaffold(
      children: [
        ResizablePane(
          minSize: 200,
          startSize: 200,
          resizableSide: ResizableSide.right,
          builder: (context, scrollController) {
            return Column(
              children: [
                Expanded(
                  child: SidebarItems(
                    currentIndex: _selectedIndex,
                    onChanged: (index) {
                      if (sidebarItems[index].isHeader) return;
                      setState(() {
                        _selectedIndex = index;
                      });
                    },
                    items: sidebarItems.map((item) {
                      if (item.isHeader) {
                        return SidebarItem(
                          label: Text(item.label),
                        );
                      }
                      return SidebarItem(
                        leading: MacosIcon(item.icon!),
                        label: Text(item.label),
                      );
                    }).toList(),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'MCP Server',
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: mcpServer.isRunning
                                  ? CupertinoColors.systemGreen
                                  : CupertinoColors.systemGrey,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            mcpServer.isRunning ? 'Running' : 'Stopped',
                            style: const TextStyle(fontSize: 11),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
        ContentArea(
          builder: (context, scrollController) {
            return IndexedStack(
              index: _selectedIndex,
              children: sidebarItems.map((item) => item.view).toList(),
            );
          },
        ),
      ],
    );
  }

  List<AppSidebarItem> _buildSidebarItems(ScreenshotProvider provider) {
    return [
      const AppSidebarItem(
        label: 'Dashboard',
        icon: CupertinoIcons.home,
      ),
      AppSidebarItem(
        label: 'Design Specifications',
        icon: CupertinoIcons.doc_text,
        view: _buildScreenshotsView(provider),
      ),
      const AppSidebarItem(
        label: 'Components',
        icon: CupertinoIcons.square_on_square,
      ),
      const AppSidebarItem(
        label: 'Colors',
        icon: CupertinoIcons.color_filter,
      ),
      const AppSidebarItem(
        label: 'Typography',
        icon: CupertinoIcons.textformat,
      ),
      const AppSidebarItem(
        label: 'Library',
        isHeader: true,
      ),
      const AppSidebarItem(
        label: 'Favorites',
        icon: CupertinoIcons.star,
      ),
      const AppSidebarItem(
        label: 'Archived',
        icon: CupertinoIcons.archivebox,
      ),
      const AppSidebarItem(
        label: 'Trash',
        icon: CupertinoIcons.trash,
      ),
      if (provider.tags.isNotEmpty)
        const AppSidebarItem(
          label: 'Tags',
          isHeader: true,
        ),
      ...provider.tags.map(
        (tag) => AppSidebarItem(
          label: tag,
          icon: CupertinoIcons.tag,
        ),
      ),
      if (provider.categories.isNotEmpty)
        const AppSidebarItem(
          label: 'Categories',
          isHeader: true,
        ),
      ...provider.categories.map(
        (category) => AppSidebarItem(
          label: category,
          icon: CupertinoIcons.folder,
        ),
      ),
      const AppSidebarItem(
        label: 'Settings',
        icon: CupertinoIcons.settings,
        view: SettingsScreen(),
      ),
    ];
  }

  Widget _buildScreenshotsView(ScreenshotProvider provider) {
    return MacosScaffold(
      toolBar: const ToolBar(
        title: Text('Design Specifications'),
        titleWidth: 250,
        actions: [],
      ),
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return Column(
              children: [
                // Search bar with real-time filter
                ScreenshotSearchBar(
                  onSearchChanged: () {
                    // Trigger provider update here if needed
                  },
                ),
                // Tag filter bar
                if (provider.tags.isNotEmpty)
                  TagFilterBar(
                    availableTags: provider.tags,
                    availableCategories: provider.categories,
                    onFilterChanged: () {
                      // Trigger provider update here if needed
                    },
                  ),
                Expanded(
                  child: provider.isLoading
                      ? const Center(child: ProgressCircle())
                      : provider.screenshots.isEmpty
                          ? _buildEmptyState()
                          : GridKeyboardHandler(
                              onPasteDetected: () =>
                                  _showUploadDialog(context),
                              onDeletePressed: () {
                                // Handle delete of selected items
                              },
                              onSelectAll: () {
                                // Handle select all
                              },
                              child: ScreenshotGridDropTarget(
                                screenshots: provider.screenshots,
                                onTap: (screenshot) {
                                  _navigateToDetail(context, screenshot.id);
                                },
                                onFilesDropped: (paths) {
                                  // Handle file drop import
                                },
                                gridBuilder: (context, isDraggingOver) {
                                  return ScreenshotGrid(
                                    screenshots: provider.screenshots,
                                    onTap: (screenshot) {
                                      _navigateToDetail(
                                          context, screenshot.id);
                                    },
                                  );
                                },
                              ),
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
}

class UploadDialog extends StatefulWidget {
  const UploadDialog({super.key});

  @override
  State<UploadDialog> createState() => _UploadDialogState();
}

class _UploadDialogState extends State<UploadDialog> {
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
        if (!mounted) return;
        final provider = context.read<ScreenshotProvider>();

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

        await provider.uploadScreenshot(
          file,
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
