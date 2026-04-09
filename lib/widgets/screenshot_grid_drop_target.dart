import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screenshot.dart';

class ScreenshotGridDropTarget extends ConsumerStatefulWidget {
  final List<Screenshot> screenshots;
  final Function(Screenshot) onTap;
  final Function(Screenshot)? onFavorite;
  final VoidCallback? onDelete;
  final Function(List<String>) onFilesDropped;
  final Widget Function(BuildContext, bool) gridBuilder;

  const ScreenshotGridDropTarget({
    super.key,
    required this.screenshots,
    required this.onTap,
    this.onFavorite,
    this.onDelete,
    required this.onFilesDropped,
    required this.gridBuilder,
  });

  @override
  ConsumerState<ScreenshotGridDropTarget> createState() =>
      _ScreenshotGridDropTargetState();
}

class _ScreenshotGridDropTargetState
    extends ConsumerState<ScreenshotGridDropTarget> {
  bool _isDraggingOver = false;

  @override
  Widget build(BuildContext context) {
    debugPrint('Building ScreenshotGridDropTarget');
    return DropTarget(
      onDragDone: (detail) {
        debugPrint(
            'DropTarget onDragDone triggered with ${detail.files.length} files');
        _handleFileDrop(detail.files);
      },
      onDragEntered: (detail) {
        debugPrint('DropTarget onDragEntered triggered');
        setState(() => _isDraggingOver = true);
      },
      onDragExited: (detail) {
        debugPrint('DropTarget onDragExited triggered');
        setState(() => _isDraggingOver = false);
      },
      child: Stack(
        children: [
          widget.gridBuilder(context, _isDraggingOver),
          // Drag overlay
          Container(
            color: _isDraggingOver
                ? CupertinoColors.systemBlue.withValues(alpha: 0.15)
                : Colors.transparent,
            child: _isDraggingOver
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          CupertinoIcons.cloud_download,
                          size: 64,
                          color:
                              CupertinoColors.systemBlue.withValues(alpha: 0.6),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Drop images to import',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w600,
                            color: CupertinoColors.systemBlue
                                .withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                    ),
                  )
                : null,
          ),
        ],
      ),
    );
  }

  void _handleFileDrop(List<dynamic> files) {
    setState(() => _isDraggingOver = false);
    debugPrint('Dropped ${files.length} items');

    final imagePaths = <String>[];

    for (var item in files) {
      if (item == null) continue;

      String? path;
      try {
        // Handle different possible types from desktop_drop
        path = item.path as String?;
      } catch (e) {
        debugPrint('Error getting path from dropped item: $e');
      }

      final currentPath = path;
      if (currentPath != null) {
        // Handle URI-encoded paths (common on some platforms/sources)
        String processedPath = currentPath;
        if (processedPath.startsWith('file://')) {
          try {
            processedPath = Uri.parse(processedPath).toFilePath();
          } catch (e) {
            debugPrint('Error parsing file URI: $e');
          }
        }

        if (_isImageFile(processedPath)) {
          debugPrint('Found valid image: $processedPath');
          imagePaths.add(processedPath);
        } else {
          debugPrint('Ignored non-image file: $processedPath');
        }
      }
    }

    if (imagePaths.isNotEmpty) {
      debugPrint('Importing ${imagePaths.length} images');
      widget.onFilesDropped(imagePaths);
    } else {
      debugPrint('No valid images found in drop');
    }
  }

  bool _isImageFile(String path) {
    final supported = [
      '.jpg',
      '.jpeg',
      '.png',
      '.gif',
      '.webp',
      '.bmp',
      '.tiff'
    ];
    return supported.any((ext) => path.toLowerCase().endsWith(ext));
  }
}
