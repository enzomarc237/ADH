import 'package:flutter/cupertino.dart';
import 'package:native_context_menu/native_context_menu.dart';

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

class AppContextMenu {
  static Widget region({
    required Widget child,
    required List<AppContextMenuItem> items,
  }) {
    final actionableItems = items.where((item) => !item.isDivider).toList();
    if (actionableItems.isEmpty) {
      return child;
    }

    final callbacksByTitle = <String, VoidCallback>{
      for (final item in actionableItems) item.label: item.onTap,
    };

    return ContextMenuRegion(
      menuItems: [
        for (final item in actionableItems) MenuItem(title: item.label),
      ],
      onItemSelected: (item) {
        callbacksByTitle[item.title]?.call();
      },
      child: child,
    );
  }
}
