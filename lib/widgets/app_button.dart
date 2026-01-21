import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_shadows.dart';
import '../theme/app_interactions.dart';

/// Modern interactive button with state feedback
/// Supports hover, pressed, disabled, and loading states
class AppButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool isDisabled;
  final AppButtonVariant variant;
  final double? width;
  final double height;
  final EdgeInsets padding;
  final Widget? icon;
  final bool iconFirst;

  const AppButton({
    Key? key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
    this.isDisabled = false,
    this.variant = AppButtonVariant.primary,
    this.width,
    this.height = 44.0,
    this.padding = const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
    this.icon,
    this.iconFirst = true,
  }) : super(key: key);

  @override
  State<AppButton> createState() => _AppButtonState();
}

class _AppButtonState extends State<AppButton> with SingleTickerProviderStateMixin {
  bool _isHovered = false;
  bool _isPressed = false;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _scaleController = AnimationController(
      duration: AppInteractions.scaleDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: AppInteractions.pressedScale)
        .animate(CurvedAnimation(parent: _scaleController, curve: AppInteractions.scaleCurve));
  }

  @override
  void dispose() {
    _scaleController.dispose();
    super.dispose();
  }

  void _handleMouseEnter(PointerEvent event) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isHovered = true);
    }
  }

  void _handleMouseExit(PointerEvent event) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isHovered = false);
      _scaleController.reverse();
    }
  }

  void _handleMouseDown(PointerEvent event) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isPressed = true);
      _scaleController.forward();
    }
  }

  void _handleMouseUp(PointerEvent event) {
    if (!widget.isDisabled && !widget.isLoading) {
      setState(() => _isPressed = false);
      _scaleController.reverse();
    }
  }

  void _handleTap() {
    if (!widget.isDisabled && !widget.isLoading && widget.onPressed != null) {
      widget.onPressed!();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isEnabled = !widget.isDisabled && !widget.isLoading;

    final (backgroundColor, foregroundColor) = _getColors(context, colors);
    final shadows = AppShadows.forState(
      context,
      isHovered: _isHovered,
      isPressed: _isPressed,
    );

    return MouseRegion(
      onEnter: _handleMouseEnter,
      onExit: _handleMouseExit,
      onHover: (_) {},
      cursor: isEnabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
      child: GestureDetector(
        onTapDown: _handleMouseDown,
        onTapUp: _handleMouseUp,
        onTapCancel: () {
          setState(() => _isPressed = false);
          _scaleController.reverse();
        },
        onTap: _handleTap,
        child: ScaleTransition(
          scale: _scaleAnimation,
          child: AnimatedContainer(
            duration: AppInteractions.microInteractionDuration,
            curve: AppInteractions.microInteractionCurve,
            width: widget.width,
            height: widget.height,
            padding: widget.padding,
            decoration: BoxDecoration(
              color: backgroundColor,
              borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              boxShadow: shadows,
            ),
            child: Stack(
              children: [
                // Main content
                AnimatedOpacity(
                  opacity: widget.isLoading ? 0.0 : 1.0,
                  duration: AppInteractions.microInteractionDuration,
                  child: Center(
                    child: _buildButtonContent(context, foregroundColor),
                  ),
                ),
                // Loading indicator
                if (widget.isLoading)
                  Center(
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(foregroundColor),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildButtonContent(BuildContext context, Color foregroundColor) {
    final spacing = AppTheme.spacingSm;
    final children = [
      if (widget.icon != null) widget.icon!,
      Text(
        widget.label,
        style: AppTheme.heading4(context, color: foregroundColor),
      ),
    ];

    if (widget.iconFirst) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: _intersperse(children, SizedBox(width: spacing)),
      );
    } else {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: _intersperse(children.reversed.toList(), SizedBox(width: spacing)),
      );
    }
  }

  (Color, Color) _getColors(BuildContext context, AppColors colors) {
    final isEnabled = !widget.isDisabled && !widget.isLoading;

    return switch (widget.variant) {
      AppButtonVariant.primary => (
          isEnabled
              ? (_isPressed
                  ? colors.primaryAccent.withValues(alpha: 0.85)
                  : _isHovered
                      ? colors.primaryAccent.withValues(alpha: 0.9)
                      : colors.primaryAccent)
              : colors.primaryAccent.withValues(alpha: AppInteractions.disabledOpacity),
          Colors.white,
        ),
      AppButtonVariant.secondary => (
          isEnabled
              ? (_isPressed
                  ? colors.elevatedLayerTwo
                  : _isHovered
                      ? colors.hoverLayer
                      : colors.accentedLayer)
              : colors.accentedLayer.withValues(alpha: AppInteractions.disabledOpacity),
          colors.textPrimary,
        ),
      AppButtonVariant.tertiary => (
          Colors.transparent,
          isEnabled
              ? (_isPressed || _isHovered ? colors.primaryAccent : colors.textSecondary)
              : colors.textDisabled,
        ),
    };
  }

  List<Widget> _intersperse(List<Widget> list, Widget separator) {
    if (list.isEmpty) return [];
    return [
      for (int i = 0; i < list.length; i++) ...[
        list[i],
        if (i < list.length - 1) separator,
      ]
    ];
  }
}

enum AppButtonVariant {
  primary,
  secondary,
  tertiary,
}
