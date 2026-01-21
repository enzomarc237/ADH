import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

/// View mode enum for grid/list toggle
enum ViewMode { grid, list }

/// Sort option enum
enum SortOption { name, date, size, type }

/// Enhanced content toolbar with Filter, Sort, and View toggle
/// Matches the reference design's modern toolbar layout
class ContentToolbar extends StatelessWidget {
  final String? searchQuery;
  final Function(String)? onSearchChanged;
  final List<String> selectedTags;
  final List<String> availableTags;
  final Function(List<String>)? onTagsChanged;
  final SortOption currentSort;
  final bool sortAscending;
  final Function(SortOption, bool)? onSortChanged;
  final ViewMode viewMode;
  final Function(ViewMode)? onViewModeChanged;

  const ContentToolbar({
    super.key,
    this.searchQuery,
    this.onSearchChanged,
    this.selectedTags = const [],
    this.availableTags = const [],
    this.onTagsChanged,
    this.currentSort = SortOption.date,
    this.sortAscending = false,
    this.onSortChanged,
    this.viewMode = ViewMode.grid,
    this.onViewModeChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppTheme.spacingLg,
        vertical: AppTheme.spacingMd,
      ),
      decoration: BoxDecoration(
        color: AppTheme.of(context).cardLayerOne,
        border: Border(
          bottom: BorderSide(color: AppTheme.of(context).borderLight),
        ),
      ),
      child: Row(
        children: [
          // Search field
          Expanded(
            child: _SearchField(
              value: searchQuery ?? '',
              onChanged: onSearchChanged,
            ),
          ),
          const SizedBox(width: AppTheme.spacingLg),
          // Filter button
          _ToolbarButton(
            icon: CupertinoIcons.slider_horizontal_3,
            label: 'Filter',
            onPressed: () => _showFilterPopup(context),
            hasBadge: selectedTags.isNotEmpty,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          // Sort dropdown
          _SortDropdown(
            currentSort: currentSort,
            ascending: sortAscending,
            onChanged: onSortChanged,
          ),
          const SizedBox(width: AppTheme.spacingSm),
          // View mode toggle
          _ViewModeToggle(
            currentMode: viewMode,
            onChanged: onViewModeChanged,
          ),
        ],
      ),
    );
  }

  void _showFilterPopup(BuildContext context) {
    // TODO: Implement filter popup with tag selection
    showCupertinoModalPopup(
      context: context,
      builder: (context) => _FilterPopup(
        availableTags: availableTags,
        selectedTags: selectedTags,
        onTagsChanged: onTagsChanged,
      ),
    );
  }
}

/// Search field widget
class _SearchField extends StatefulWidget {
  final String value;
  final Function(String)? onChanged;

  const _SearchField({
    required this.value,
    this.onChanged,
  });

  @override
  State<_SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<_SearchField> {
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 36,
      decoration: BoxDecoration(
        color: AppTheme.of(context).baseBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: CupertinoTextField(
        controller: _controller,
        placeholder: 'Search files...',
        placeholderStyle: AppTheme.bodyMedium(context),
        padding: const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
        decoration: const BoxDecoration(),
        prefix: Padding(
          padding: const EdgeInsets.only(left: AppTheme.spacingSm),
          child: Icon(
            CupertinoIcons.search,
            size: 16,
            color: AppTheme.of(context).textTertiary,
          ),
        ),
        suffix: widget.value.isNotEmpty
            ? GestureDetector(
                onTap: () {
                  _controller.clear();
                  widget.onChanged?.call('');
                },
                child: Padding(
                  padding: const EdgeInsets.only(right: AppTheme.spacingSm),
                  child: Icon(
                    CupertinoIcons.xmark_circle_fill,
                    size: 16,
                    color: AppTheme.of(context).textTertiary,
                  ),
                ),
              )
            : null,
        onChanged: widget.onChanged,
      ),
    );
  }
}

/// Toolbar button widget
class _ToolbarButton extends StatefulWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool hasBadge;

  const _ToolbarButton({
    required this.icon,
    required this.label,
    this.onPressed,
    this.hasBadge = false,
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
        onTap: widget.onPressed,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          decoration: BoxDecoration(
            color: _isHovering
                ? AppTheme.of(context).baseBackground
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: AppTheme.of(context).borderLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Stack(
                children: [
                  Icon(widget.icon,
                      size: 16, color: AppTheme.of(context).textSecondary),
                  if (widget.hasBadge)
                    Positioned(
                      right: -2,
                      top: -2,
                      child: Container(
                        width: 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: AppTheme.of(context).primaryAccent,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(width: AppTheme.spacingXs),
              Text(widget.label, style: AppTheme.labelMedium(context)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Transparent color for backgrounds
class Colors {
  static const Color transparent = Color(0x00000000);
}

/// Sort dropdown widget
class _SortDropdown extends StatefulWidget {
  final SortOption currentSort;
  final bool ascending;
  final Function(SortOption, bool)? onChanged;

  const _SortDropdown({
    required this.currentSort,
    required this.ascending,
    this.onChanged,
  });

  @override
  State<_SortDropdown> createState() => _SortDropdownState();
}

class _SortDropdownState extends State<_SortDropdown> {
  bool _isHovering = false;

  String _getSortLabel(SortOption option) {
    switch (option) {
      case SortOption.name:
        return 'Name';
      case SortOption.date:
        return 'Date';
      case SortOption.size:
        return 'Size';
      case SortOption.type:
        return 'Type';
    }
  }

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: () => _showSortOptions(context),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          decoration: BoxDecoration(
            color: _isHovering
                ? AppTheme.of(context).baseBackground
                : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
            border: Border.all(color: AppTheme.of(context).borderLight),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                CupertinoIcons.arrow_up_arrow_down,
                size: 14,
                color: AppTheme.of(context).textSecondary,
              ),
              const SizedBox(width: AppTheme.spacingXs),
              Text('Sort', style: AppTheme.labelMedium(context)),
              const SizedBox(width: AppTheme.spacingXs),
              Icon(
                CupertinoIcons.chevron_down,
                size: 12,
                color: AppTheme.of(context).textTertiary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showSortOptions(BuildContext context) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: const Text('Sort By'),
        actions: SortOption.values.map((option) {
          final isSelected = option == widget.currentSort;
          return CupertinoActionSheetAction(
            onPressed: () {
              Navigator.pop(context);
              widget.onChanged?.call(option, !widget.ascending);
            },
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(_getSortLabel(option)),
                if (isSelected) ...[
                  const SizedBox(width: 8),
                  Icon(
                    widget.ascending
                        ? CupertinoIcons.arrow_up
                        : CupertinoIcons.arrow_down,
                    size: 14,
                  ),
                ],
              ],
            ),
          );
        }).toList(),
        cancelButton: CupertinoActionSheetAction(
          onPressed: () => Navigator.pop(context),
          isDefaultAction: true,
          child: const Text('Cancel'),
        ),
      ),
    );
  }
}

/// View mode toggle widget
class _ViewModeToggle extends StatelessWidget {
  final ViewMode currentMode;
  final Function(ViewMode)? onChanged;

  const _ViewModeToggle({
    required this.currentMode,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: AppTheme.of(context).baseBackground,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: AppTheme.of(context).borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ViewModeButton(
            icon: CupertinoIcons.square_grid_2x2,
            isSelected: currentMode == ViewMode.grid,
            onPressed: () => onChanged?.call(ViewMode.grid),
          ),
          _ViewModeButton(
            icon: CupertinoIcons.list_bullet,
            isSelected: currentMode == ViewMode.list,
            onPressed: () => onChanged?.call(ViewMode.list),
          ),
        ],
      ),
    );
  }
}

class _ViewModeButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback? onPressed;

  const _ViewModeButton({
    required this.icon,
    required this.isSelected,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.of(context).primaryAccent
              : Colors.transparent,
          borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
        ),
        child: Icon(
          icon,
          size: 16,
          color: isSelected
              ? CupertinoColors.white
              : AppTheme.of(context).textSecondary,
        ),
      ),
    );
  }
}

/// Filter popup for tag selection
class _FilterPopup extends StatefulWidget {
  final List<String> availableTags;
  final List<String> selectedTags;
  final Function(List<String>)? onTagsChanged;

  const _FilterPopup({
    required this.availableTags,
    required this.selectedTags,
    this.onTagsChanged,
  });

  @override
  State<_FilterPopup> createState() => _FilterPopupState();
}

class _FilterPopupState extends State<_FilterPopup> {
  late Set<String> _selected;

  @override
  void initState() {
    super.initState();
    _selected = widget.selectedTags.toSet();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      margin: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.of(context).cardLayerOne,
        borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(AppTheme.spacingLg),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppTheme.of(context).borderLight),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Filter by Tags', style: AppTheme.headingSmall(context)),
                GestureDetector(
                  onTap: () {
                    widget.onTagsChanged?.call(_selected.toList());
                    Navigator.pop(context);
                  },
                  child: Text(
                    'Done',
                    style: AppTheme.labelMedium(context).copyWith(
                      color: AppTheme.of(context).primaryAccent,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: widget.availableTags.isEmpty
                ? Center(
                    child: Text('No tags available',
                        style: AppTheme.bodyMedium(context)),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(AppTheme.spacingMd),
                    itemCount: widget.availableTags.length,
                    itemBuilder: (context, index) {
                      final tag = widget.availableTags[index];
                      final isSelected = _selected.contains(tag);
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            if (isSelected) {
                              _selected.remove(tag);
                            } else {
                              _selected.add(tag);
                            }
                          });
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            vertical: AppTheme.spacingMd,
                            horizontal: AppTheme.spacingSm,
                          ),
                          child: Row(
                            children: [
                              Container(
                                width: 20,
                                height: 20,
                                decoration: BoxDecoration(
                                  color: isSelected
                                      ? AppTheme.of(context).primaryAccent
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(4),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.of(context).primaryAccent
                                        : AppTheme.of(context).borderMedium,
                                  ),
                                ),
                                child: isSelected
                                    ? const Icon(
                                        CupertinoIcons.checkmark,
                                        size: 14,
                                        color: CupertinoColors.white,
                                      )
                                    : null,
                              ),
                              const SizedBox(width: AppTheme.spacingMd),
                              Text(tag, style: AppTheme.bodyLarge(context)),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
