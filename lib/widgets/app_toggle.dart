import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import '../theme/app_interactions.dart';

/// Modern toggle switch widget
/// Provides clear visual feedback for on/off states
class AppToggle extends StatefulWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  final String? label;
  final String? description;
  final bool enabled;

  const AppToggle({
    Key? key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<AppToggle> createState() => _AppToggleState();
}

class _AppToggleState extends State<AppToggle> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _positionAnimation;
  bool _isHovered = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppInteractions.scaleDuration,
      vsync: this,
    );
    _updateAnimation();
  }

  void _updateAnimation() {
    if (widget.value) {
      _animationController.forward();
    } else {
      _animationController.reverse();
    }
  }

  @override
  void didUpdateWidget(AppToggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value) {
      _updateAnimation();
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleToggle() {
    if (widget.enabled) {
      widget.onChanged(!widget.value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return GestureDetector(
      onTap: _handleToggle,
      child: MouseRegion(
        onEnter: (_) => setState(() => _isHovered = true),
        onExit: (_) => setState(() => _isHovered = false),
        cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                // Toggle switch
                _buildToggleSwitch(context, colors),
                if (widget.label != null) ...[
                  SizedBox(width: AppTheme.spacingMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          widget.label!,
                          style: AppTheme.heading4(context),
                        ),
                        if (widget.description != null) ...[
                          SizedBox(height: AppTheme.spacingXs),
                          Text(
                            widget.description!,
                            style: AppTheme.bodySmall(
                              context,
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildToggleSwitch(BuildContext context, AppTheme colors) {
    const switchWidth = 44.0;
    const switchHeight = 24.0;
    const knobRadius = 10.0;
    const padding = 2.0;

    return AnimatedBuilder(
      animation: _positionAnimation,
      builder: (context, child) {
        _positionAnimation = Tween<double>(
          begin: 0,
          end: switchWidth - switchHeight,
        ).animate(_animationController);

        return Container(
          width: switchWidth,
          height: switchHeight,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(switchHeight / 2),
            color: _getBackgroundColor(context, colors),
            border: Border.all(
              color: _isHovered
                  ? AppTheme.of(context).primaryAccent.withValues(alpha: 0.5)
                  : Colors.transparent,
              width: 2,
            ),
          ),
          child: Stack(
            children: [
              Positioned(
                left: padding + _positionAnimation.value,
                top: padding,
                child: Container(
                  width: switchHeight - padding * 2,
                  height: switchHeight - padding * 2,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.1),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Color _getBackgroundColor(BuildContext context, AppTheme colors) {
    if (!widget.enabled) {
      return colors.accentedLayer.withValues(alpha: 0.5);
    }
    if (widget.value) {
      return AppTheme.of(context).primaryAccent;
    }
    return _isHovered
        ? colors.hoverLayer
        : colors.accentedLayer;
  }
}
