import 'package:desktop_drop/desktop_drop.dart';
import 'package:flutter/cupertino.dart';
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
    return DropTarget(
      onDragDone: (detail) {
        _handleFileDrop(detail.files);
      },
      onDragEntered: (detail) {
        setState(() => _isDraggingOver = true);
      },
      onDragExited: (detail) {
        setState(() => _isDraggingOver = false);
      },
      child: Stack(
        children: [
          widget.gridBuilder(context, _isDraggingOver),
          // Drag overlay
          if (_isDraggingOver)
            Container(
              color: CupertinoColors.systemBlue.withValues(alpha: 0.15),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      CupertinoIcons.cloud_download,
                      size: 64,
                      color: CupertinoColors.systemBlue.withValues(alpha: 0.6),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Drop images to import',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color:
                            CupertinoColors.systemBlue.withValues(alpha: 0.7),
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  void _handleFileDrop(List<dynamic> files) {
    setState(() => _isDraggingOver = false);

    final imagePaths = files
        .where((f) => f != null)
        .map((f) => f.path as String)
        .where((path) => _isImageFile(path))
        .toList();

    if (imagePaths.isNotEmpty) {
      widget.onFilesDropped(imagePaths);
    }
  }

  bool _isImageFile(String path) {
    final supported = ['.jpg', '.jpeg', '.png', '.gif', '.webp'];
    return supported.any((ext) => path.toLowerCase().endsWith(ext));
  }
}
