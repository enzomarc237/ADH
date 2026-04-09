import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

/// Compact folder card widget matching the reference design
/// Shows folder icon with colored background, title, and subtitle
class FolderCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final Color? accentColor;
  final VoidCallback? onTap;
  final VoidCallback? onMorePressed;

  const FolderCard({
    super.key,
    required this.title,
    this.subtitle,
    this.accentColor,
    this.onTap,
    this.onMorePressed,
  });

  @override
  State<FolderCard> createState() => _FolderCardState();
}

class _FolderCardState extends State<FolderCard> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final color = widget.accentColor ?? AppTheme.of(context).primaryAccent;

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          width: 160,
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: AppTheme.of(context).cardLayerOne,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(
              color: _isHovering
                  ? color.withValues(alpha: 0.3)
                  : AppTheme.of(context).borderLight,
            ),
            boxShadow: _isHovering
                ? AppTheme.cardShadowHover(context)
                : AppTheme.cardShadow(context),
          ),
          child: Row(
            children: [
              // Folder icon with colored background
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                ),
                child: Icon(
                  CupertinoIcons.folder_fill,
                  size: 20,
                  color: color,
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              // Title and subtitle
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.of(context).textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.subtitle!,
                        style: AppTheme.bodySmall(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // More button (3-dot menu)
              if (widget.onMorePressed != null)
                GestureDetector(
                  onTap: widget.onMorePressed,
                  child: Icon(
                    CupertinoIcons.ellipsis_vertical,
                    size: 16,
                    color: AppTheme.of(context).textTertiary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
