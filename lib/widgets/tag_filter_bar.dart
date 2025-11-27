import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/screenshot_providers.dart';

class TagFilterBar extends ConsumerStatefulWidget {
  final List<String> availableTags;
  final List<String> availableCategories;
  final VoidCallback onFilterChanged;

  const TagFilterBar({
    super.key,
    required this.availableTags,
    required this.availableCategories,
    required this.onFilterChanged,
  });

  @override
  ConsumerState<TagFilterBar> createState() => _TagFilterBarState();
}

class _TagFilterBarState extends ConsumerState<TagFilterBar> {
  late ScrollController _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedTags = ref.watch(selectedTagsProvider);
    final showFavoritesOnly = ref.watch(showFavoritesOnlyProvider);

    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        border: const Border(
          bottom: BorderSide(
            color: CupertinoColors.systemGrey5,
            width: 0.5,
          ),
        ),
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
          child: Row(
            children: [
              // Favorites filter
              _FilterChip(
                label: 'Favorites',
                icon: CupertinoIcons.heart_fill,
                isSelected: showFavoritesOnly,
                onTap: () {
                  ref
                      .read(showFavoritesOnlyProvider.notifier)
                      .state = !showFavoritesOnly;
                  widget.onFilterChanged();
                },
              ),
              const SizedBox(width: 8),
              // Tag divider
              if (widget.availableTags.isNotEmpty) ...[
                Container(
                  width: 1,
                  height: 24,
                  color: CupertinoColors.systemGrey5,
                  margin: const EdgeInsets.symmetric(horizontal: 8),
                ),
                // Tags
                ...widget.availableTags.map((tag) {
                  final isSelected = selectedTags.contains(tag);
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: _FilterChip(
                      label: tag,
                      isSelected: isSelected,
                      onTap: () {
                        final updated = {...selectedTags};
                        if (isSelected) {
                          updated.remove(tag);
                        } else {
                          updated.add(tag);
                        }
                        ref.read(selectedTagsProvider.notifier).state =
                            updated.toList();
                        widget.onFilterChanged();
                      },
                    ),
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatefulWidget {
  final String label;
  final IconData? icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.icon,
  });

  @override
  State<_FilterChip> createState() => _FilterChipState();
}

class _FilterChipState extends State<_FilterChip> {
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
            color: widget.isSelected
                ? CupertinoColors.systemBlue.withValues(alpha: 0.15)
                : _isHovering
                    ? CupertinoColors.systemGrey6
                    : CupertinoColors.systemBackground,
            border: Border.all(
              color: widget.isSelected
                  ? CupertinoColors.systemBlue
                  : _isHovering
                      ? CupertinoColors.systemGrey4
                      : CupertinoColors.systemGrey5,
            ),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 14,
                  color: widget.isSelected
                      ? CupertinoColors.systemBlue
                      : CupertinoColors.systemGrey,
                ),
                const SizedBox(width: 6),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: widget.isSelected
                      ? CupertinoColors.systemBlue
                      : CupertinoColors.systemGrey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
