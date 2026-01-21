import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Context menu item definition
class AppContextMenuItem {
  final String label;
  final IconData? icon;
  final VoidCallback onTap;
  final bool isDivider;
  final bool isDestructive;

  AppContextMenuItem({
    required this.label,
    this.icon,
    required this.onTap,
    this.isDivider = false,
    this.isDestructive = false,
  });

  // Divider factory
  factory AppContextMenuItem.divider() {
    return AppContextMenuItem(
      label: '',
      onTap: () {},
      isDivider: true,
    );
  }
}

/// Context menu for right-click actions
class AppContextMenu {
  static Future<void> show(
    BuildContext context, {
    required Offset position,
    required List<AppContextMenuItem> items,
  }) async {
    final overlay = Overlay.of(context);
    final entry = OverlayEntry(
      builder: (context) => _ContextMenuOverlay(
        position: position,
        items: items,
      ),
    );

    overlay.insert(entry);

    // Remove overlay after 5 seconds if not clicked
    Future.delayed(const Duration(seconds: 5), () {
      entry.remove();
    });
  }
}

class _ContextMenuOverlay extends StatefulWidget {
  final Offset position;
  final List<AppContextMenuItem> items;

  const _ContextMenuOverlay({
    required this.position,
    required this.items,
  });

  @override
  State<_ContextMenuOverlay> createState() => _ContextMenuOverlayState();
}

class _ContextMenuOverlayState extends State<_ContextMenuOverlay> {
  late Offset _position;

  @override
  void initState() {
    super.initState();
    _position = widget.position;
    
    // Adjust position if menu goes off-screen
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final mediaQuery = MediaQuery.of(context);
      if (_position.dx + 200 > mediaQuery.size.width) {
        _position = Offset(_position.dx - 200, _position.dy);
      }
      if (_position.dy + (widget.items.length * 40) > mediaQuery.size.height) {
        _position = Offset(_position.dx, _position.dy - (widget.items.length * 40));
      }
      setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return GestureDetector(
      onTap: () => Navigator.of(context).pop(),
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: Stack(
          children: [
            Positioned(
              left: _position.dx,
              top: _position.dy,
              child: Container(
                constraints: const BoxConstraints(minWidth: 200),
                decoration: BoxDecoration(
                  color: colors.cardLayerOne,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.2),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (int i = 0; i < widget.items.length; i++) ...[
                      if (widget.items[i].isDivider)
                        Divider(
                          color: colors.borderLight,
                          height: 1,
                          thickness: 1,
                        )
                      else
                        _ContextMenuItemWidget(
                          item: widget.items[i],
                          onTap: () {
                            widget.items[i].onTap();
                            Navigator.of(context).pop();
                          },
                        ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ContextMenuItemWidget extends StatefulWidget {
  final AppContextMenuItem item;
  final VoidCallback onTap;

  const _ContextMenuItemWidget({
    required this.item,
    required this.onTap,
  });

  @override
  State<_ContextMenuItemWidget> createState() => _ContextMenuItemWidgetState();
}

class _ContextMenuItemWidgetState extends State<_ContextMenuItemWidget> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          color: _isHovered ? colors.hoverLayer : Colors.transparent,
          padding: EdgeInsets.symmetric(
            horizontal: AppTheme.spacingMd,
            vertical: AppTheme.spacingSm,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.item.icon != null) ...[
                Icon(
                  widget.item.icon,
                  size: 16,
                  color: widget.item.isDestructive
                      ? colors.error
                      : colors.textSecondary,
                ),
                SizedBox(width: AppTheme.spacingMd),
              ],
              Text(
                widget.item.label,
                style: AppTheme.bodySmall(
                  context,
                  color: widget.item.isDestructive
                      ? colors.error
                      : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
