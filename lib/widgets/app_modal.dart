import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';
import '../theme/app_blurs.dart';
import '../theme/app_shadows.dart';
import '../theme/app_interactions.dart';

/// Modern modal dialog with glassmorphic effects
/// Uses backdrop blur and modern elevation for premium feel
class AppModal extends StatefulWidget {
  final String? title;
  final Widget child;
  final List<AppModalAction> actions;
  final VoidCallback? onDismiss;
  final bool barrierDismissible;
  final double maxWidth;
  final EdgeInsets padding;

  const AppModal({
    Key? key,
    this.title,
    required this.child,
    this.actions = const [],
    this.onDismiss,
    this.barrierDismissible = true,
    this.maxWidth = 500,
    this.padding = const EdgeInsets.all(24.0),
  }) : super(key: key);

  @override
  State<AppModal> createState() => _AppModalState();

  /// Show this modal as a dialog
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    String? title,
    List<AppModalAction> actions = const [],
    VoidCallback? onDismiss,
    bool barrierDismissible = true,
  }) {
    return showDialog(
      context: context,
      barrierDismissible: barrierDismissible,
      builder: (context) => AppModal(
        title: title,
        child: child,
        actions: actions,
        onDismiss: onDismiss,
        barrierDismissible: barrierDismissible,
      ),
    );
  }
}

class _AppModalState extends State<AppModal> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: AppInteractions.largeDuration,
      vsync: this,
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: AppInteractions.largeCurve));
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0)
        .animate(CurvedAnimation(parent: _animationController, curve: AppInteractions.largeCurve));
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleDismiss() {
    _animationController.reverse().then((_) {
      if (mounted) {
        Navigator.of(context).pop();
        widget.onDismiss?.call();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return AnimatedBuilder(
      animation: _animationController,
      builder: (context, child) {
        return Dialog(
          backgroundColor: Colors.transparent,
          barrierColor: Colors.black.withValues(alpha: 0.5 * _fadeAnimation.value),
          child: GestureDetector(
            onTap: widget.barrierDismissible ? _handleDismiss : null,
            child: Scaffold(
              backgroundColor: Colors.transparent,
              body: Stack(
                children: [
                  // Blur backdrop
                  if (_fadeAnimation.value > 0)
                    AppBlurs.getModalBlur(
                      child: Container(
                        color: Colors.black.withValues(alpha: 0.3 * _fadeAnimation.value),
                      ),
                    ),
                  // Modal content
                  Center(
                    child: GestureDetector(
                      onTap: () {}, // Prevent dismissal on modal tap
                      child: ScaleTransition(
                        scale: _scaleAnimation,
                        child: FadeTransition(
                          opacity: _fadeAnimation,
                          child: Container(
                            constraints: BoxConstraints(maxWidth: widget.maxWidth),
                            margin: const EdgeInsets.all(24.0),
                            decoration: BoxDecoration(
                              color: colors.baseBackground,
                              borderRadius: BorderRadius.circular(AppTheme.radiusXL),
                              boxShadow: AppShadows.elevation4(context),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Header
                                if (widget.title != null) ...[
                                  Padding(
                                    padding: EdgeInsets.all(AppTheme.spacingLg),
                                    child: Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            widget.title!,
                                            style: AppTheme.heading2(context),
                                          ),
                                        ),
                                        GestureDetector(
                                          onTap: _handleDismiss,
                                          child: Icon(
                                            Icons.close,
                                            color: colors.textSecondary,
                                            size: 20,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Divider(
                                    color: colors.borderLight,
                                    height: 1,
                                    thickness: 1,
                                  ),
                                ],
                                // Content
                                Flexible(
                                  child: SingleChildScrollView(
                                    padding: widget.padding,
                                    child: widget.child,
                                  ),
                                ),
                                // Actions
                                if (widget.actions.isNotEmpty) ...[
                                  Divider(
                                    color: colors.borderLight,
                                    height: 1,
                                    thickness: 1,
                                  ),
                                  Padding(
                                    padding: EdgeInsets.all(AppTheme.spacingMd),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.end,
                                      children: [
                                        ...widget.actions
                                            .asMap()
                                            .entries
                                            .map((entry) {
                                          final index = entry.key;
                                          final action = entry.value;
                                          return Padding(
                                            padding: EdgeInsets.only(
                                              left: index > 0 ? AppTheme.spacingSm : 0,
                                            ),
                                            child: _buildActionButton(context, action),
                                          );
                                        }),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildActionButton(BuildContext context, AppModalAction action) {
    return GestureDetector(
      onTap: action.onPressed,
      child: Container(
        padding: EdgeInsets.symmetric(
          horizontal: AppTheme.spacingLg,
          vertical: AppTheme.spacingSm,
        ),
        decoration: BoxDecoration(
          color: action.isPrimary
              ? AppTheme.of(context).primaryAccent
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          border: action.isPrimary
              ? null
              : Border.all(color: AppTheme.of(context).borderLight),
        ),
        child: Text(
          action.label,
          style: AppTheme.heading4(
            context,
            color: action.isPrimary ? Colors.white : AppTheme.of(context).textPrimary,
          ),
        ),
      ),
    );
  }
}

class AppModalAction {
  final String label;
  final VoidCallback? onPressed;
  final bool isPrimary;

  AppModalAction({
    required this.label,
    this.onPressed,
    this.isPrimary = false,
  });
}
