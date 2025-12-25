import 'package:flutter/material.dart';
import './enhanced_image_viewer.dart';

/// A widget that displays a screenshot image with caching and fallback behavior.
/// Uses [EnhancedImageViewer] for enhanced interaction capabilities.
class CachedScreenshotImage extends StatelessWidget {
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
  Widget build(BuildContext context) {
    return EnhancedImageViewer(
      imagePath: imagePath,
      fit: fit,
      width: width,
      height: height,
    );
  }
}