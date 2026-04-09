import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';

/// Modern text input field with macOS styling
/// Supports error state, helper text, and focus feedback
class AppTextInput extends StatefulWidget {
  final String? label;
  final String? placeholder;
  final String? helperText;
  final String? errorText;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final int? maxLines;
  final int? minLines;
  final bool obscureText;
  final TextInputType keyboardType;
  final TextInputAction textInputAction;
  final EdgeInsets padding;
  final double height;

  const AppTextInput({
    Key? key,
    this.label,
    this.placeholder,
    this.helperText,
    this.errorText,
    this.controller,
    this.onChanged,
    this.maxLines = 1,
    this.minLines,
    this.obscureText = false,
    this.keyboardType = TextInputType.text,
    this.textInputAction = TextInputAction.done,
    this.padding = const EdgeInsets.symmetric(horizontal: 10.0, vertical: 8.0),
    this.height = 32.0,
  }) : super(key: key);

  @override
  State<AppTextInput> createState() => _AppTextInputState();
}

class _AppTextInputState extends State<AppTextInput> {
  late FocusNode _focusNode;
  bool _isFocused = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    setState(() => _isFocused = _focusNode.hasFocus);
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);
    final isError = widget.errorText != null && widget.errorText!.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        // Label
        if (widget.label != null) ...[
          Text(
            widget.label!,
            style: AppTheme.caption(context),
          ),
          const SizedBox(height: 8.0),
        ],
        // Input field
        Container(
          height: widget.maxLines == 1 ? widget.height : null,
          padding: widget.padding,
          decoration: BoxDecoration(
            color: isError ? colors.error.withValues(alpha: 0.1) : colors.accentedLayer,
            border: Border.all(
              color: _isFocused
                  ? colors.primaryAccent
                  : isError
                      ? colors.error
                      : colors.borderLight,
              width: _isFocused ? 2.0 : 1.0,
            ),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          child: TextField(
            controller: widget.controller,
            focusNode: _focusNode,
            onChanged: widget.onChanged,
            obscureText: widget.obscureText,
            keyboardType: widget.keyboardType,
            textInputAction: widget.textInputAction,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            style: AppTheme.bodyRegular(context),
            decoration: InputDecoration(
              border: InputBorder.none,
              hintText: widget.placeholder,
              hintStyle: AppTheme.bodyRegular(context, color: colors.textTertiary),
              isDense: true,
              contentPadding: EdgeInsets.zero,
            ),
          ),
        ),
        // Helper or error text
        if (widget.helperText != null || isError) ...[
          const SizedBox(height: 6.0),
          Text(
            isError ? widget.errorText! : widget.helperText!,
            style: AppTheme.caption(
              context,
              color: isError ? colors.error : colors.textTertiary,
            ),
          ),
        ],
      ],
    );
  }
}
