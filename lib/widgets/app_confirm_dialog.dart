import 'package:flutter/material.dart';
import '../theme/app_theme.dart';
import 'app_modal.dart';

/// Confirmation dialog for destructive actions
/// Prevents accidental data loss with clear messaging
class AppConfirmDialog {
  static Future<bool> confirm(
    BuildContext context, {
    required String title,
    required String description,
    String confirmText = 'Confirm',
    String cancelText = 'Cancel',
    bool isDestructive = false,
  }) {
    return showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _ConfirmDialogWidget(
        title: title,
        description: description,
        confirmText: confirmText,
        cancelText: cancelText,
        isDestructive: isDestructive,
      ),
    ).then((value) => value ?? false);
  }
}

class _ConfirmDialogWidget extends StatelessWidget {
  final String title;
  final String description;
  final String confirmText;
  final String cancelText;
  final bool isDestructive;

  const _ConfirmDialogWidget({
    required this.title,
    required this.description,
    required this.confirmText,
    required this.cancelText,
    required this.isDestructive,
  });

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return AppModal(
      title: title,
      maxWidth: 400,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            description,
            style: AppTheme.bodyRegular(context, color: colors.textSecondary),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: AppTheme.spacingLg),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              GestureDetector(
                onTap: () => Navigator.of(context).pop(false),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingLg,
                    vertical: AppTheme.spacingSm,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: colors.borderLight),
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                  child: Text(
                    cancelText,
                    style: AppTheme.heading4(context, color: colors.textPrimary),
                  ),
                ),
              ),
              SizedBox(width: AppTheme.spacingMd),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(true),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: AppTheme.spacingLg,
                    vertical: AppTheme.spacingSm,
                  ),
                  decoration: BoxDecoration(
                    color: isDestructive ? colors.error : colors.primaryAccent,
                    borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                  ),
                  child: Text(
                    confirmText,
                    style: AppTheme.heading4(context, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
      actions: [],
    );
  }
}
