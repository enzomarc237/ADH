import 'dart:io';
import 'dart:async';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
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
  double _initialScale = 1.0;
  Offset _initialPosition = Offset.zero;
  bool _isDoubleTapping = false;
  late Timer _doubleTapTimer;

  @override
  void initState() {
    super.initState();
    _controller = TransformationController();
    _initialScale = 1.0;
    _initialPosition = Offset.zero;
    _doubleTapTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() => _isDoubleTapping = false);
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    _doubleTapTimer.cancel();
    super.dispose();
  }

  /// Handle scale updates (pinch zoom)
  void _handleScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      // Combine scale with current scale, clamped between 0.5 and 5.0
      _initialScale = (_initialScale * details.scale).clamp(0.5, 5.0);
    });
    // Apply the new scale to the controller
    _controller.value = Matrix4.diagonal3Values(_initialScale, _initialScale, 1.0);
  }

  /// Handle pan updates (drag to move)
  void _handlePanUpdate(DragUpdateDetails details) {
    setState(() {
      // Update position based on drag delta
      _initialPosition += details.delta;
    });
    // Apply translation to the controller
    _controller.value = Matrix4.diagonal3Values(_initialScale, _initialScale, 1.0)
      ..translate(_initialPosition.dx, _initialPosition.dy);
  }

  /// Handle double-tap to toggle between zoom levels
  void _handleDoubleTap(TapUpDetails details) {
    final currentScale = _controller.value.getMaxScaleOnAxis();
    if (currentScale > 1.0) {
      // Currently zoomed in, reset to original size and position
      _initialScale = 1.0;
      _initialPosition = Offset.zero;
    } else {
      // Currently at original size, zoom in to focal point
      _initialScale = 2.0;
      // Keep the tapped position centered by translating appropriately
      final localPosition = details.localPosition;
      final renderBox = context.findRenderObject() as RenderBox?;
      if (renderBox != null) {
        final globalPosition = renderBox.localToGlobal(localPosition);
        final width = MediaQuery.of(context).size.width;
        final height = MediaQuery.of(context).size.height;
        final centerX = globalPosition.dx - width / 2;
        final centerY = globalPosition.dy - height / 2;
        _initialPosition = Offset(centerX, centerY);
      }
    }
    setState(() {
      _controller.value = Matrix4.diagonal3Values(_initialScale, _initialScale, 1.0)
        ..translate(_initialPosition.dx, _initialPosition.dy);
    });
    _isDoubleTapping = true;
    _doubleTapTimer.cancel();
    _doubleTapTimer = Timer(const Duration(milliseconds: 300), () {
      setState(() => _isDoubleTapping = false);
    });
  }

  /// Reset zoom and position to original state
  void _resetZoom() {
    setState(() {
      _initialScale = 1.0;
      _initialPosition = Offset.zero;
    });
    _controller.value = Matrix4.diagonal3Values(_initialScale, _initialScale, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final scale = _controller.value.getMaxScaleOnAxis();
    final isZoomActive = scale > 1.0;

    return Stack(
      children: [
        // Main interactive viewer
        InteractiveViewer(
          transformationController: _controller,
          minScale: 0.5,
          maxScale: 5.0,
          panEnabled: true,
          scaleEnabled: true,
          onScaleUpdate: (details) => _handleScaleUpdate(details),
          onPanUpdate: (details) => _handlePanUpdate(details),
          onDoubleTap: (details) => _handleDoubleTap(details),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            child: Image.file(
              File(widget.imagePath),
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