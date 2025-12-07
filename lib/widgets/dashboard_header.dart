import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

/// Dashboard header with personalized welcome message and action buttons
/// Matches the reference design with "Welcome Back, {username}! 👋"
class DashboardHeader extends StatelessWidget {
  final String? userName;
  final VoidCallback? onUploadPressed;
  final VoidCallback? onCreatePressed;

  const DashboardHeader({
    super.key,
    this.userName,
    this.onUploadPressed,
    this.onCreatePressed,
  });

  @override
  Widget build(BuildContext context) {
    final displayName = userName ?? 'User';

    return Container(
      color: AppTheme.of(context).backgroundCard,
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingXl,
        vertical: AppTheme.spacingLg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Welcome message
          Text(
            'Welcome Back, $displayName! 👋',
            style: AppTheme.headingLarge(context),
          ),
          // Action buttons
          Row(
            children: [
              // Upload button
              _ActionButton(
                icon: CupertinoIcons.arrow_up_circle_fill,
                label: 'Upload',
                isPrimary: true,
                onPressed: onUploadPressed,
              ),
              const SizedBox(width: AppTheme.spacingSm),
              // Create button
              _ActionButton(
                icon: CupertinoIcons.plus_circle,
                label: 'Create',
                isPrimary: false,
                onPressed: onCreatePressed,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ActionButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isPrimary;
  final VoidCallback? onPressed;

  const _ActionButton({
    required this.icon,
    required this.label,
    required this.isPrimary,
    this.onPressed,
  });

  @override
  State<_ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<_ActionButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          decoration: BoxDecoration(
            color: widget.isPrimary
                ? (_isHovering
                    ? AppTheme.of(context).primaryOrangeDark
                    : AppTheme.of(context).primaryOrange)
                : (_isHovering
                    ? AppTheme.of(context).borderLight
                    : AppTheme.of(context).backgroundCard),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: widget.isPrimary
                ? null
                : Border.all(color: AppTheme.of(context).borderMedium),
            boxShadow: widget.isPrimary ? AppTheme.cardShadow(context) : null,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: widget.isPrimary
                    ? CupertinoColors.white
                    : AppTheme.of(context).textPrimary,
              ),
              const SizedBox(width: AppTheme.spacingXs),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: widget.isPrimary
                      ? CupertinoColors.white
                      : AppTheme.of(context).textPrimary,
                ),
              ),
              if (!widget.isPrimary) ...[
                const SizedBox(width: AppTheme.spacingXs),
                Icon(
                  CupertinoIcons.chevron_down,
                  size: 12,
                  color: AppTheme.of(context).textSecondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
