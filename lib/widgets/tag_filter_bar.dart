import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/screenshot_providers.dart';
import '../theme/app_theme.dart';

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
        color: AppTheme.of(context).baseBackground,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.of(context).borderLight,
            width: 0.5,
          ),
        ),
      ),
      child: SingleChildScrollView(
        controller: _scrollController,
        scrollDirection: Axis.horizontal,
        child: Padding(
          padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingXl, vertical: AppTheme.spacingMd),
          child: Row(
            children: [
              // Favorites filter
              _FilterChip(
                label: 'Favorites',
                icon: CupertinoIcons.heart_fill,
                isSelected: showFavoritesOnly,
                onTap: () {
                  ref.read(showFavoritesOnlyProvider.notifier).state =
                      !showFavoritesOnly;
                  widget.onFilterChanged();
                },
              ),
              const SizedBox(width: AppTheme.spacingSm),
              // Tag divider
              if (widget.availableTags.isNotEmpty) ...[
                Container(
                  width: 1,
                  height: 24,
                  color: AppTheme.of(context).borderLight,
                  margin: const EdgeInsets.symmetric(
                      horizontal: AppTheme.spacingSm),
                ),
                // Tags
                ...widget.availableTags.map((tag) {
                  final isSelected = selectedTags.contains(tag);
                  return Padding(
                    padding: const EdgeInsets.only(right: AppTheme.spacingSm),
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
          padding: const EdgeInsets.symmetric(
              horizontal: AppTheme.spacingMd, vertical: AppTheme.spacingSm),
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppTheme.of(context).info.withValues(alpha: 0.15)
                : _isHovering
                    ? AppTheme.of(context).cardLayerOne
                    : AppTheme.of(context).baseBackground,
            border: Border.all(
              color: widget.isSelected
                  ? AppTheme.of(context).info
                  : _isHovering
                      ? AppTheme.of(context).borderMedium
                      : AppTheme.of(context).borderLight,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.icon != null) ...[
                Icon(
                  widget.icon,
                  size: 14,
                  color: widget.isSelected
                      ? AppTheme.of(context).info
                      : AppTheme.of(context).textTertiary,
                ),
                const SizedBox(width: AppTheme.spacingSm),
              ],
              Text(
                widget.label,
                style: TextStyle(
                  fontSize: AppTheme.bodySmall(context).fontSize ?? 12,
                  fontWeight:
                      widget.isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: widget.isSelected
                      ? AppTheme.of(context).info
                      : AppTheme.of(context).textTertiary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
