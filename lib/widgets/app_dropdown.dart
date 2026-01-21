import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';

/// Modern dropdown select widget
/// Provides clean selection interface with macOS styling
class AppDropdown<T> extends StatefulWidget {
  final String? label;
  final T? value;
  final List<AppDropdownItem<T>> items;
  final ValueChanged<T?> onChanged;
  final String? helperText;
  final bool enabled;

  const AppDropdown({
    Key? key,
    this.label,
    this.value,
    required this.items,
    required this.onChanged,
    this.helperText,
    this.enabled = true,
  }) : super(key: key);

  @override
  State<AppDropdown<T>> createState() => _AppDropdownState<T>();
}

class _AppDropdownState<T> extends State<AppDropdown<T>> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final selectedItem = widget.items.where((item) => item.value == widget.value).firstOrNull;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTheme.caption(context),
          ),
          SizedBox(height: AppTheme.spacingSm),
        ],
        MouseRegion(
          onEnter: (_) => setState(() => _isHovered = true),
          onExit: (_) => setState(() => _isHovered = false),
          cursor: widget.enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
          child: GestureDetector(
            onTap: widget.enabled
                ? () => _showDropdownMenu(context, colors, selectedItem)
                : null,
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: AppTheme.spacingMd,
                vertical: AppTheme.spacingSm,
              ),
              decoration: BoxDecoration(
                color: _isHovered && widget.enabled
                    ? colors.hoverLayer
                    : colors.accentedLayer,
                border: Border.all(color: colors.borderLight),
                borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Expanded(
                    child: Text(
                      selectedItem?.label ?? 'Select...',
                      style: AppTheme.bodyRegular(
                        context,
                        color: selectedItem != null
                            ? colors.textPrimary
                            : colors.textTertiary,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  SizedBox(width: AppTheme.spacingSm),
                  Icon(
                    Icons.arrow_drop_down,
                    color: colors.textSecondary,
                    size: 20,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (widget.helperText != null) ...[
          SizedBox(height: AppTheme.spacingSm),
          Text(
            widget.helperText!,
            style: AppTheme.caption(context, color: colors.textTertiary),
          ),
        ],
      ],
    );
  }

  void _showDropdownMenu(
    BuildContext context,
    AppTheme colors,
    AppDropdownItem<T>? selectedItem,
  ) {
    final RenderBox renderBox = context.findRenderObject() as RenderBox;
    final offset = renderBox.localToGlobal(Offset.zero);

    showMenu<T>(
      context: context,
      position: RelativeRect.fromLTRB(
        offset.dx,
        offset.dy + renderBox.size.height + 8,
        offset.dx + renderBox.size.width,
        0,
      ),
      items: widget.items
          .map((item) => PopupMenuItem<T>(
                value: item.value,
                enabled: !item.disabled,
                child: Row(
                  children: [
                    if (item.icon != null) ...[
                      Icon(item.icon, size: 16),
                      SizedBox(width: AppTheme.spacingSm),
                    ],
                    Expanded(
                      child: Text(
                        item.label,
                        style: AppTheme.bodyRegular(
                          context,
                          color: item.disabled ? colors.textDisabled : colors.textPrimary,
                        ),
                      ),
                    ),
                    if (selectedItem?.value == item.value) ...[
                      SizedBox(width: AppTheme.spacingSm),
                      Icon(Icons.check, color: colors.primaryAccent, size: 16),
                    ],
                  ],
                ),
              ))
          .toList(),
      elevation: 4.0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
      ),
    ).then((value) {
      if (value != null && mounted) {
        widget.onChanged(value);
      }
    });
  }
}

class AppDropdownItem<T> {
  final String label;
  final T value;
  final IconData? icon;
  final bool disabled;

  AppDropdownItem({
    required this.label,
    required this.value,
    this.icon,
    this.disabled = false,
  });
}
