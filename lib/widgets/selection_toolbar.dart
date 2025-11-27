import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/screenshot_providers.dart';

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
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      decoration: BoxDecoration(
        color: CupertinoColors.systemBlue.withValues(alpha: 0.1),
        border: const Border(
          bottom: BorderSide(
            color: CupertinoColors.systemGrey5,
            width: 0.5,
          ),
        ),
      ),
      child: Row(
        children: [
          Text(
            '${selectedScreenshots.length} selected',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: CupertinoColors.systemBlue,
            ),
          ),
          const Spacer(),
          // Clear selection
          _ToolbarButton(
            icon: CupertinoIcons.xmark,
            label: 'Deselect',
            onTap: onClearSelection,
          ),
          const SizedBox(width: 12),
          // Favorite selected
          _ToolbarButton(
            icon: CupertinoIcons.heart,
            label: 'Favorite',
            onTap: onFavoriteSelected,
          ),
          const SizedBox(width: 12),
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
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: _isHovering
                ? (widget.isDanger
                    ? CupertinoColors.systemRed.withValues(alpha: 0.1)
                    : CupertinoColors.systemBlue.withValues(alpha: 0.1))
                : CupertinoColors.transparent,
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            children: [
              Icon(
                widget.icon,
                size: 16,
                color: widget.isDanger
                    ? CupertinoColors.systemRed
                    : CupertinoColors.systemBlue,
              ),
              const SizedBox(width: 6),
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  color: widget.isDanger
                      ? CupertinoColors.systemRed
                      : CupertinoColors.systemBlue,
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
