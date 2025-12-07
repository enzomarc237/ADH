import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/screenshot_providers.dart';
import '../theme/app_theme.dart';

class SelectionToolbar extends ConsumerWidget {
  final VoidCallback onDeleteSelected;
  final VoidCallback onFavoriteSelected;
  final VoidCallback onClearSelection;

  const SelectionToolbar({
    super.key,
    required this.onDeleteSelected,
    required this.onFavoriteSelected,
    required this.onClearSelection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedScreenshots = ref.watch(selectedScreenshotsProvider);

    if (selectedScreenshots.isEmpty) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
          horizontal: AppTheme.spacingXl, vertical: AppTheme.spacingMd),
      decoration: BoxDecoration(
        color: AppTheme.of(context).info.withValues(alpha: 0.1),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.of(context).borderLight,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            '${selectedScreenshots.length} selected',
            style: TextStyle(
              fontSize: AppTheme.bodyLarge(context).fontSize,
              fontWeight: FontWeight.w600,
              color: AppTheme.of(context).info,
            ),
          ),
          const Spacer(),
          // Clear selection
          _ToolbarButton(
            icon: CupertinoIcons.xmark,
            label: 'Deselect',
            onTap: onClearSelection,
          ),
          SizedBox(width: AppTheme.spacingMd),
          // Favorite selected
          _ToolbarButton(
            icon: CupertinoIcons.heart,
            label: 'Favorite',
            onTap: onFavoriteSelected,
          ),
          SizedBox(width: AppTheme.spacingMd),
          // Delete selected
          _ToolbarButton(
            icon: CupertinoIcons.trash,
            label: 'Delete',
            isDanger: true,
            onTap: onDeleteSelected,
          ),
        ],
      ),
    );
  }
}

class _ToolbarButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final bool isDanger;
  final VoidCallback onTap;

  const _ToolbarButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.isDanger = false,
  });

  @override
  State<_ToolbarButton> createState() => _ToolbarButtonState();
}

class _ToolbarButtonState extends State<_ToolbarButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd, vertical: AppTheme.spacingSm),
          decoration: BoxDecoration(
            color: _isHovering
                ? (widget.isDanger
                    ? AppTheme.of(context).error.withValues(alpha: 0.1)
                    : AppTheme.of(context).info.withValues(alpha: 0.1))
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: widget.isDanger
                    ? AppTheme.of(context).error
                    : AppTheme.of(context).info,
              ),
              SizedBox(width: AppTheme.spacingSm),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: AppTheme.bodySmall(context).fontSize,
                  color: widget.isDanger
                      ? AppTheme.of(context).error
                      : AppTheme.of(context).info,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
