import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Settings section container with optional collapsible header
class AppSettingsSection extends StatefulWidget {
  final String title;
  final List<Widget> children;
  final bool collapsible;
  final bool initiallyExpanded;
  final VoidCallback? onExpanded;
  final VoidCallback? onCollapsed;

  const AppSettingsSection({
    Key? key,
    required this.title,
    required this.children,
    this.collapsible = false,
    this.initiallyExpanded = true,
    this.onExpanded,
    this.onCollapsed,
  }) : super(key: key);

  @override
  State<AppSettingsSection> createState() => _AppSettingsSectionState();
}

class _AppSettingsSectionState extends State<AppSettingsSection>
    with SingleTickerProviderStateMixin {
  late bool _isExpanded;
  late AnimationController _expandController;
  late Animation<double> _expandAnimation;

  @override
  void initState() {
    super.initState();
    _isExpanded = widget.initiallyExpanded;
    _expandController = AnimationController(
      duration: const Duration(milliseconds: 200),
      vsync: this,
    );
    _expandAnimation = Tween<double>(begin: 0, end: 1)
        .animate(CurvedAnimation(parent: _expandController, curve: Curves.easeOut));
    if (_isExpanded) {
      _expandController.forward();
    }
  }

  @override
  void dispose() {
    _expandController.dispose();
    super.dispose();
  }

  void _toggleExpanded() {
    setState(() => _isExpanded = !_isExpanded);
    if (_isExpanded) {
      _expandController.forward();
      widget.onExpanded?.call();
    } else {
      _expandController.reverse();
      widget.onCollapsed?.call();
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Header
        GestureDetector(
          onTap: widget.collapsible ? _toggleExpanded : null,
          child: MouseRegion(
            cursor: widget.collapsible
                ? SystemMouseCursors.click
                : MouseCursor.defer,
            child: Padding(
              padding: EdgeInsets.symmetric(
                vertical: AppTheme.spacingMd,
                horizontal: AppTheme.spacingLg,
              ),
              child: Row(
                children: [
                  if (widget.collapsible)
                    RotationTransition(
                      turns: Tween<double>(begin: 0, end: 0.5)
                          .animate(_expandAnimation),
                      child: Icon(
                        Icons.chevron_right,
                        color: colors.textSecondary,
                      ),
                    ),
                  if (widget.collapsible)
                    SizedBox(width: AppTheme.spacingMd),
                  Text(
                    widget.title,
                    style: AppTheme.heading3(context),
                  ),
                ],
              ),
            ),
          ),
        ),
        // Divider
        Divider(
          color: colors.borderLight,
          height: 1,
          thickness: 1,
        ),
        // Content
        SizeTransition(
          sizeFactor: _expandAnimation,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: EdgeInsets.all(AppTheme.spacingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    for (int i = 0; i < widget.children.length; i++) ...[
                      widget.children[i],
                      if (i < widget.children.length - 1)
                        SizedBox(height: AppTheme.spacingLg),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Settings field group for organizing related settings
class AppSettingsField extends StatelessWidget {
  final String label;
  final String? description;
  final Widget content;
  final String? errorText;

  const AppSettingsField({
    Key? key,
    required this.label,
    required this.content,
    this.description,
    this.errorText,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: AppTheme.heading4(context),
        ),
        if (description != null) ...[
          SizedBox(height: AppTheme.spacingXs),
          Text(
            description!,
            style: AppTheme.bodySmall(
              context,
              color: colors.textSecondary,
            ),
          ),
        ],
        SizedBox(height: AppTheme.spacingMd),
        content,
        if (errorText != null) ...[
          SizedBox(height: AppTheme.spacingSm),
          Text(
            errorText!,
            style: AppTheme.caption(context, color: colors.error),
          ),
        ],
      ],
    );
  }
}
