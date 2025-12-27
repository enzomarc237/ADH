import 'dart:io';
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../theme/app_theme.dart';
import 'package:vector_math/vector_math_64.dart' as vector_math;

/// Enhanced image viewer with full gesture support:
/// - Pinch-to-zoom
/// - Double-tap to toggle zoom
/// - Pan via drag
/// - Reset zoom button
/// - Zoom level indicator
/// - Accessible controls
class EnhancedImageViewer extends StatefulWidget {
  final String imagePath;
  final BoxFit fit;
  final double? width;
  final double? height;

  const EnhancedImageViewer({
    super.key,
    required this.imagePath,
    this.fit = BoxFit.contain,
    this.width,
    this.height,
  });

  @override
  State<EnhancedImageViewer> createState() => _EnhancedImageViewerState();
}

class _EnhancedImageViewerState extends State<EnhancedImageViewer> {
  late final TransformationController _controller;
  bool _isDoubleTapping = false;
  late Timer _doubleTapTimer;

  @override
  void initState() {
    super.initState();
    _controller = TransformationController();
    _doubleTapTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isDoubleTapping = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _doubleTapTimer.cancel();
    super.dispose();
  }

  /// Handle double-tap to toggle between zoom levels
  void _handleDoubleTap(TapUpDetails details) {
    final currentScale = _controller.value.getMaxScaleOnAxis();
    if (currentScale > 1.0) {
      // Currently zoomed in, reset to original size and position
      _resetZoom();
    } else {
      // Currently at original size, zoom in to focal point
      final localPosition = details.localPosition;
      final Matrix4 matrix = Matrix4.identity()
        ..translate(-localPosition.dx, -localPosition.dy)
        ..scale(2.0)
        ..translate(localPosition.dx, localPosition.dy);
      
      setState(() {
        _controller.value = matrix;
      });
    }
    
    setState(() => _isDoubleTapping = true);
    _doubleTapTimer.cancel();
    _doubleTapTimer = Timer(const Duration(milliseconds: 300), () {
      if (mounted) setState(() => _isDoubleTapping = false);
    });
  }

  /// Reset zoom and position to original state
  void _resetZoom() {
    setState(() {
      _controller.value = Matrix4.identity();
    });
  }

  @override
  Widget build(BuildContext context) {
    final scale = _controller.value.getMaxScaleOnAxis();
    final isZoomActive = scale > 1.0;

    return Stack(
      children: [
        // Main interactive viewer
        GestureDetector(
          onDoubleTapDown: (details) {}, // Required for TapUpDetails to have localPosition
          onDoubleTapUp: (details) => _handleDoubleTap(details),
          child: InteractiveViewer(
            transformationController: _controller,
            minScale: 0.5,
            maxScale: 5.0,
            panEnabled: true,
            scaleEnabled: true,
            onInteractionUpdate: (details) {
              setState(() {}); // Rebuild to update zoom indicator
            },
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              child: _buildImage(),
            ),
          ),
        ),

        // Simple zoom controls (shown when zoomed)
        if (isZoomActive)
          Positioned(
            top: 16,
            left: 16,
            child: _ZoomControlBar(
              isZoomActive: isZoomActive,
              onReset: _resetZoom,
            ),
          ),

        // Zoom indicator
        if (isZoomActive)
          Positioned(
            right: 16,
            bottom: 16,
            child: _ZoomIndicator(
              scale: scale,
            ),
          ),
      ],
    );
  }

  Widget _buildImage() {
    if (kIsWeb || widget.imagePath.startsWith('http')) {
      return Image.network(
        widget.imagePath,
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    } else {
      return Image.file(
        File(widget.imagePath),
        fit: widget.fit,
        width: widget.width,
        height: widget.height,
        errorBuilder: (context, error, stackTrace) => _buildErrorWidget(),
      );
    }
  }

  Widget _buildErrorWidget() {
    return const Center(
      child: Icon(
        CupertinoIcons.photo,
        size: 48,
        color: CupertinoColors.systemGrey,
      ),
    );
  }
}

class _ZoomControlBar extends StatelessWidget {
  final bool isZoomActive;
  final VoidCallback onReset;

  const _ZoomControlBar({
    super.key,
    required this.isZoomActive,
    required this.onReset,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: CupertinoColors.black.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Reset button
          CupertinoButton(
            padding: const EdgeInsets.all(AppTheme.spacingSm),
            onPressed: onReset,
            child: const Text('Reset', style: TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}

class _ZoomIndicator extends StatelessWidget {
  final double scale;

  const _ZoomIndicator({
    super.key,
    required this.scale,
  });

  @override
  Widget build(BuildContext context) {
    final roundedScale = (scale * 100).roundToDouble();
    final label = '$roundedScale%';

    return Container(
      padding: const EdgeInsets.all(AppTheme.spacingXs),
      decoration: BoxDecoration(
        color: CupertinoColors.black.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          color: CupertinoColors.white,
        ),
      ),
    );
  }
}