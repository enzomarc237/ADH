import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';

class GridKeyboardHandler extends StatefulWidget {
  final Widget child;
  final VoidCallback? onPasteDetected;
  final VoidCallback? onDeletePressed;
  final VoidCallback? onSelectAll;

  const GridKeyboardHandler({
    super.key,
    required this.child,
    this.onPasteDetected,
    this.onDeletePressed,
    this.onSelectAll,
  });

  @override
  State<GridKeyboardHandler> createState() => _GridKeyboardHandlerState();
}

class _GridKeyboardHandlerState extends State<GridKeyboardHandler> {
  late FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _focusNode,
      onKeyEvent: _handleKeyEvent,
      child: GestureDetector(
        onTap: () => _focusNode.requestFocus(),
        child: widget.child,
      ),
    );
  }

  KeyEventResult _handleKeyEvent(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) {
      return KeyEventResult.ignored;
    }

    final keyboard = HardwareKeyboard.instance;

    // Cmd+V (macOS) or Ctrl+V (Linux/Windows) for paste
    if (event.logicalKey == LogicalKeyboardKey.keyV) {
      final isMacOS = keyboard.isMetaPressed;
      final isLinuxWindows = keyboard.isControlPressed;

      if (isMacOS || isLinuxWindows) {
        widget.onPasteDetected?.call();
        return KeyEventResult.handled;
      }
    }

    // Delete key
    if (event.logicalKey == LogicalKeyboardKey.delete ||
        event.logicalKey == LogicalKeyboardKey.backspace) {
      widget.onDeletePressed?.call();
      return KeyEventResult.handled;
    }

    // Cmd+A (macOS) or Ctrl+A for select all
    if (event.logicalKey == LogicalKeyboardKey.keyA) {
      final isMacOS = keyboard.isMetaPressed;
      final isLinuxWindows = keyboard.isControlPressed;

      if (isMacOS || isLinuxWindows) {
        widget.onSelectAll?.call();
        return KeyEventResult.handled;
      }
    }

    return KeyEventResult.ignored;
  }
}
