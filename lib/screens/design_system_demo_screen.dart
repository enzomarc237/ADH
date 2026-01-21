import 'package:flutter/material.dart';
import 'package:macos_ui/macos_ui.dart';

import '../theme/app_theme.dart';
import '../widgets/app_button.dart';
import '../widgets/app_card.dart';
import '../widgets/app_text_input.dart';
import '../widgets/app_toggle.dart';
import '../widgets/app_dropdown.dart';
import '../widgets/app_badge.dart';
import '../widgets/app_toast.dart';
import '../widgets/app_empty_state.dart';
import '../widgets/app_error_state.dart';
import '../widgets/app_modal.dart';
import '../widgets/app_view_toggle.dart' as toggle_widget;

/// Design system demo screen showcasing all modern components
class DesignSystemDemoScreen extends StatefulWidget {
  const DesignSystemDemoScreen({Key? key}) : super(key: key);

  @override
  State<DesignSystemDemoScreen> createState() => _DesignSystemDemoScreenState();
}

class _DesignSystemDemoScreenState extends State<DesignSystemDemoScreen> {
  late TextEditingController _textController;
  bool _toggleValue = false;
  String? _selectedOption = '1';
  toggle_widget.AppViewType _viewType = toggle_widget.AppViewType.grid;

  @override
  void initState() {
    super.initState();
    _textController = TextEditingController();
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return MacosScaffold(
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              child: Padding(
                padding: EdgeInsets.all(AppTheme.spacingLg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header
                    Text(
                      'Design System Demo',
                      style: AppTheme.displayHero(context),
                    ),
                    SizedBox(height: AppTheme.spacingXl),
                    Text(
                      'Modern Component Library Showcase',
                      style: AppTheme.bodyLarge(
                        context,
                        color: colors.textSecondary,
                      ),
                    ),
                    SizedBox(height: AppTheme.spacingXxxl),

                    // Buttons Section
                    _buildSection(
                      title: 'Buttons',
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          spacing: AppTheme.spacingMd,
                          children: [
                            AppButton(
                              label: 'Primary',
                              onPressed: () => AppToast.success(
                                context,
                                'Primary button clicked',
                              ),
                            ),
                            AppButton(
                              label: 'Secondary',
                              onPressed: () {},
                              variant: AppButtonVariant.secondary,
                            ),
                            AppButton(
                              label: 'Tertiary',
                              onPressed: () {},
                              variant: AppButtonVariant.tertiary,
                            ),
                            AppButton(
                              label: 'Disabled',
                              onPressed: null,
                              isDisabled: true,
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Cards Section
                    _buildSection(
                      title: 'Cards',
                      children: [
                        AppCard(
                          interactive: true,
                          onTap: () => AppToast.info(context, 'Card tapped'),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Interactive Card',
                                style: AppTheme.heading3(context),
                              ),
                              SizedBox(height: AppTheme.spacingSm),
                              Text(
                                'This is a modern card with elevation and hover effects',
                                style: AppTheme.bodyRegular(
                                  context,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    // Input Fields Section
                    _buildSection(
                      title: 'Input Fields',
                      children: [
                        AppTextInput(
                          label: 'Email Address',
                          placeholder: 'user@example.com',
                          helperText: 'We\'ll never share your email',
                          controller: _textController,
                        ),
                        SizedBox(height: AppTheme.spacingLg),
                        AppTextInput(
                          label: 'Password (with error)',
                          placeholder: '••••••••',
                          obscureText: true,
                          errorText: 'Password must be at least 8 characters',
                        ),
                      ],
                    ),

                    // Toggle & Dropdown Section
                    _buildSection(
                      title: 'Forms',
                      children: [
                        AppToggle(
                          value: _toggleValue,
                          onChanged: (value) => setState(() => _toggleValue = value),
                          label: 'Enable notifications',
                          description: 'Receive updates about your library',
                        ),
                        SizedBox(height: AppTheme.spacingLg),
                        AppDropdown<String>(
                          label: 'Theme preference',
                          value: _selectedOption,
                          items: [
                            AppDropdownItem(label: 'Light', value: '1'),
                            AppDropdownItem(label: 'Dark', value: '2'),
                            AppDropdownItem(label: 'Auto', value: '3'),
                          ],
                          onChanged: (value) =>
                              setState(() => _selectedOption = value),
                        ),
                      ],
                    ),

                    // Badges Section
                    _buildSection(
                      title: 'Badges',
                      children: [
                        Wrap(
                          spacing: AppTheme.spacingSm,
                          runSpacing: AppTheme.spacingSm,
                          children: [
                            AppBadge(label: 'Default', icon: Icons.star),
                            AppBadge(
                              label: 'Success',
                              backgroundColor: colors.success,
                              textColor: Colors.white,
                            ),
                            AppBadge(
                              label: 'Warning',
                              backgroundColor: colors.warning,
                              textColor: Colors.white,
                            ),
                            AppBadge(
                              label: 'Removable',
                              icon: Icons.close,
                              onRemove: () {},
                            ),
                          ],
                        ),
                      ],
                    ),

                    // View Toggle Section
                    _buildSection(
                      title: 'View Toggle',
                      children: [
                        toggle_widget.AppViewToggle(
                          value: _viewType,
                          onChanged: (view) =>
                              setState(() => _viewType = view),
                        ),
                        SizedBox(height: AppTheme.spacingMd),
                        Text(
                          'Current view: ${_viewType == toggle_widget.AppViewType.grid ? 'Grid' : 'List'}',
                          style: AppTheme.bodySmall(context),
                        ),
                      ],
                    ),

                    // Dialogs Section
                    _buildSection(
                      title: 'Dialogs & Modals',
                      children: [
                        Wrap(
                          spacing: AppTheme.spacingSm,
                          children: [
                            AppButton(
                              label: 'Show Modal',
                              onPressed: () => _showModalDialog(context),
                            ),
                            AppButton(
                              label: 'Show Empty State',
                              onPressed: () => _showEmptyState(context),
                              variant: AppButtonVariant.secondary,
                            ),
                            AppButton(
                              label: 'Show Error State',
                              onPressed: () => _showErrorState(context),
                              variant: AppButtonVariant.secondary,
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Notifications Section
                    _buildSection(
                      title: 'Notifications',
                      children: [
                        Wrap(
                          spacing: AppTheme.spacingSm,
                          children: [
                            AppButton(
                              label: 'Success Toast',
                              onPressed: () => AppToast.success(
                                context,
                                'Operation completed successfully!',
                              ),
                            ),
                            AppButton(
                              label: 'Error Toast',
                              onPressed: () => AppToast.error(
                                context,
                                'Something went wrong. Please try again.',
                              ),
                              variant: AppButtonVariant.secondary,
                            ),
                            AppButton(
                              label: 'Warning Toast',
                              onPressed: () => AppToast.warning(
                                context,
                                'Please be careful with this action.',
                              ),
                              variant: AppButtonVariant.secondary,
                            ),
                          ],
                        ),
                      ],
                    ),

                    // Typography Section
                    _buildSection(
                      title: 'Typography',
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Display/Hero', style: AppTheme.displayHero(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Heading 1', style: AppTheme.heading1(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Heading 2', style: AppTheme.heading2(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Heading 3', style: AppTheme.heading3(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Heading 4', style: AppTheme.heading4(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Body Large', style: AppTheme.bodyLarge(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Body Regular', style: AppTheme.bodyRegular(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Body Small', style: AppTheme.bodySmall(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Caption', style: AppTheme.caption(context)),
                            SizedBox(height: AppTheme.spacingSm),
                            Text('Code', style: AppTheme.code(context)),
                          ],
                        ),
                      ],
                    ),

                    SizedBox(height: AppTheme.spacingXxxl),
                  ],
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    final colors = AppTheme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTheme.heading2(context)),
        SizedBox(height: AppTheme.spacingMd),
        Container(
          padding: EdgeInsets.all(AppTheme.spacingLg),
          decoration: BoxDecoration(
            color: colors.cardLayerOne,
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            border: Border.all(color: colors.borderLight),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (int i = 0; i < children.length; i++) ...[
                children[i],
                if (i < children.length - 1)
                  SizedBox(height: AppTheme.spacingLg),
              ]
            ],
          ),
        ),
        SizedBox(height: AppTheme.spacingXxl),
      ],
    );
  }

  void _showModalDialog(BuildContext context) {
    AppModal.show(
      context,
      title: 'Welcome',
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'This is a modern modal dialog with glassmorphic backdrop effects.',
            style: AppTheme.bodyRegular(context),
          ),
          SizedBox(height: AppTheme.spacingMd),
          Text(
            'Try the buttons below to see different actions.',
            style: AppTheme.bodySmall(
              context,
              color: AppTheme.of(context).textSecondary,
            ),
          ),
        ],
      ),
      actions: [
        AppModalAction(label: 'Cancel'),
        AppModalAction(
          label: 'Confirm',
          isPrimary: true,
          onPressed: () {
            Navigator.pop(context);
            AppToast.success(context, 'Confirmed!');
          },
        ),
      ],
    );
  }

  void _showEmptyState(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: AppEmptyState(
          icon: Icons.inbox,
          title: 'No Items',
          description: 'Start by creating your first item to see it here.',
          actions: [
            AppEmptyStateAction(
              label: 'Create Item',
              onPressed: () {
                Navigator.pop(context);
                AppToast.success(context, 'Item created!');
              },
            ),
          ],
        ),
      ),
    );
  }

  void _showErrorState(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => Dialog(
        child: AppErrorState(
          title: 'Connection Error',
          description: 'Unable to connect to the server',
          errorDetails: 'Timeout after 30 seconds',
          onRetry: () {
            Navigator.pop(context);
            AppToast.info(context, 'Retrying...');
          },
        ),
      ),
    );
  }
}
