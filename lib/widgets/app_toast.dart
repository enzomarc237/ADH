import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_interactions.dart';

/// Toast notification system for user feedback
/// Supports success, error, warning, and info messages
enum AppToastType {
  success,
  error,
  warning,
  info,
}

class AppToast {
  static OverlayEntry? _currentOverlayEntry;

  /// Show a toast notification
  static void show(
    BuildContext context, {
    required String message,
    AppToastType type = AppToastType.info,
    Duration duration = const Duration(seconds: 3),
    VoidCallback? onDismiss,
  }) {
    // Remove existing toast
    _currentOverlayEntry?.remove();

    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => _AppToastWidget(
        message: message,
        type: type,
        duration: duration,
        onDismiss: () {
          _currentOverlayEntry?.remove();
          _currentOverlayEntry = null;
          onDismiss?.call();
        },
      ),
    );

    overlay.insert(entry);
    _currentOverlayEntry = entry;
  }

  static void success(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.success);
  }

  static void error(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.error);
  }

  static void warning(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.warning);
  }

  static void info(BuildContext context, String message) {
    show(context, message: message, type: AppToastType.info);
  }
}

class _AppToastWidget extends StatefulWidget {
  final String message;
  final AppToastType type;
  final Duration duration;
  final VoidCallback onDismiss;

  const _AppToastWidget({
    required this.message,
    required this.type,
    required this.duration,
    required this.onDismiss,
  });

  @override
  State<_AppToastWidget> createState() => _AppToastWidgetState();
}

class _AppToastWidgetState extends State<_AppToastWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<Offset> _slideAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppInteractions.microInteractionDuration,
      vsync: this,
    );

    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 100),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: AppInteractions.microInteractionCurve,
    ));

    _fadeAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(
      parent: _animationController,
      curve: AppInteractions.microInteractionCurve,
    ));

    _animationController.forward();

    Future.delayed(widget.duration, () {
      if (mounted) {
        _animationController.reverse().then((_) {
          if (mounted) {
            widget.onDismiss();
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final (backgroundColor, iconColor, icon) = _getStyleForType(colors);

    return Positioned(
      bottom: 24,
      right: 24,
      child: SlideTransition(
        position: _slideAnimation,
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Container(
            constraints: const BoxConstraints(maxWidth: 400),
            padding: EdgeInsets.all(AppTheme.spacingMd),
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(icon, color: iconColor, size: 20),
                SizedBox(width: AppTheme.spacingMd),
                Expanded(
                  child: Text(
                    widget.message,
                    style: AppTheme.bodyRegular(context),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                SizedBox(width: AppTheme.spacingMd),
                GestureDetector(
                  onTap: widget.onDismiss,
                  child: Icon(
                    Icons.close,
                    color: colors.textSecondary,
                    size: 18,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  (Color, Color, IconData) _getStyleForType(AppColors colors) {
    return switch (widget.type) {
      AppToastType.success => (
          colors.success.withValues(alpha: 0.95),
          Colors.white,
          Icons.check_circle,
        ),
      AppToastType.error => (
          colors.error.withValues(alpha: 0.95),
          Colors.white,
          Icons.error,
        ),
      AppToastType.warning => (
          colors.warning.withValues(alpha: 0.95),
          Colors.white,
          Icons.warning,
        ),
      AppToastType.info => (
          colors.info.withValues(alpha: 0.95),
          Colors.white,
          Icons.info,
        ),
    };
  }
}
