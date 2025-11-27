import 'dart:io';
import 'package:flutter/cupertino.dart';
import '../services/file_storage_service.dart';

class CachedScreenshotImage extends StatefulWidget {
  final String imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;

  const CachedScreenshotImage({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
  });

  @override
  State<CachedScreenshotImage> createState() => _CachedScreenshotImageState();
}

class _CachedScreenshotImageState extends State<CachedScreenshotImage> {
  late final FileStorageService _fileStorageService;
  late Future<String> _thumbnailPath;

  @override
  void initState() {
    super.initState();
    _fileStorageService = FileStorageService();
    _thumbnailPath = _fileStorageService.getThumbnailPath(widget.imagePath);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _thumbnailPath,
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Center(
            child: CupertinoActivityIndicator(),
          );
        }

        final thumbPath = snapshot.data!;
        final thumbFile = File(thumbPath);

        return FutureBuilder<bool>(
          future: thumbFile.exists(),
          builder: (context, existsSnapshot) {
            if (!existsSnapshot.hasData) {
              return const Center(
                child: CupertinoActivityIndicator(),
              );
            }

            // Use thumbnail if available, fall back to full image
            final imagePath =
                existsSnapshot.data! ? thumbPath : widget.imagePath;

            return _buildImage(imagePath);
          },
        );
      },
    );
  }

  Widget _buildImage(String imagePath) {
    final file = File(imagePath);

    return Image.file(
      file,
      fit: widget.fit,
      width: widget.width,
      height: widget.height,
      errorBuilder: (context, error, stackTrace) {
        return const Center(
          child: Icon(
            CupertinoIcons.photo,
            size: 48,
            color: CupertinoColors.systemGrey,
          ),
        );
      },
    );
  }
}
