import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

enum AppViewType {
  grid,
  list,
}

/// Toggle between grid and list view
class AppViewToggle extends StatefulWidget {
  final AppViewType value;
  final ValueChanged<AppViewType> onChanged;

  const AppViewToggle({
    Key? key,
    required this.value,
    required this.onChanged,
  }) : super(key: key);

  @override
  State<AppViewToggle> createState() => _AppViewToggleState();
}

class _AppViewToggleState extends State<AppViewToggle> {
  late AppViewType _hoveredView;

  @override
  void initState() {
    super.initState();
    _hoveredView = widget.value;
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: colors.accentedLayer,
        borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
        border: Border.all(color: colors.borderLight),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildToggleButton(
            context,
            view: AppViewType.grid,
            icon: Icons.dashboard,
            label: 'Grid',
            colors: colors,
          ),
          Container(
            width: 1,
            height: 24,
            color: colors.borderLight,
          ),
          _buildToggleButton(
            context,
            view: AppViewType.list,
            icon: Icons.list,
            label: 'List',
            colors: colors,
          ),
        ],
      ),
    );
  }

  Widget _buildToggleButton(
    BuildContext context, {
    required AppViewType view,
    required IconData icon,
    required String label,
    required AppColors colors,
  }) {
    final isActive = widget.value == view;
    final isHovered = _hoveredView == view;

    return MouseRegion(
      onEnter: (_) => setState(() => _hoveredView = view),
      onExit: (_) => setState(() => _hoveredView = widget.value),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: () => widget.onChanged(view),
        child: Container(
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          decoration: BoxDecoration(
            color: isActive
                ? colors.primaryAccent
                : isHovered
                    ? colors.hoverLayer
                    : Colors.transparent,
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium - 1),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 16,
                color: isActive ? Colors.white : colors.textSecondary,
              ),
              SizedBox(width: AppTheme.spacingXs),
              Text(
                label,
                style: AppTheme.caption(
                  context,
                  color: isActive ? Colors.white : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
