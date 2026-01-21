import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_shadows.dart';

/// Modern card widget with elevation system
/// Automatically handles light/dark theme colors and shadows
class AppCard extends StatefulWidget {
  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsets padding;
  final double elevation;
  final bool interactive;
  final Color? backgroundColor;
  final double borderRadius;

  const AppCard({
    Key? key,
    required this.child,
    this.onTap,
    this.padding = const EdgeInsets.all(16.0),
    this.elevation = 2,
    this.interactive = false,
    this.backgroundColor,
    this.borderRadius = AppTheme.radiusLarge,
  }) : super(key: key);

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isHovered = false;

  void _handleMouseEnter(PointerEvent event) {
    if (widget.interactive) {
      setState(() => _isHovered = true);
    }
  }

  void _handleMouseExit(PointerEvent event) {
    if (widget.interactive) {
      setState(() => _isHovered = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final backgroundColor = widget.backgroundColor ?? colors.cardLayerOne;
    
    // Determine shadows based on hover state
    final shadows = _isHovered && widget.interactive
        ? AppShadows.elevation2(context)
        : _getShadowsForElevation(context, widget.elevation);

    return MouseRegion(
      onEnter: _handleMouseEnter,
      onExit: _handleMouseExit,
      cursor: widget.interactive ? SystemMouseCursors.click : MouseCursor.defer,
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(widget.borderRadius),
            boxShadow: shadows,
          ),
          child: widget.child,
        ),
      ),
    );
  }

  List<BoxShadow> _getShadowsForElevation(BuildContext context, double elevation) {
    if (elevation <= 0) return [];
    if (elevation == 1) return AppShadows.elevation1(context);
    if (elevation == 2) return AppShadows.elevation2(context);
    if (elevation == 3) return AppShadows.elevation3(context);
    if (elevation >= 4) return AppShadows.elevation4(context);
    return [];
  }
}
