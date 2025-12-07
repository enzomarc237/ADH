import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:provider/provider.dart';
import '../providers/settings_provider.dart';
import '../services/mcp_server_service.dart';
import '../services/database_service.dart';
import '../services/file_storage_service.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _portController = TextEditingController();
  final _openaiApiKeyController = TextEditingController();
  final _geminiApiKeyController = TextEditingController();

  @override
  void initState() {
    super.initState();
    final settings = context.read<SettingsProvider>();
    _portController.text = settings.mcpPort.toString();
    _openaiApiKeyController.text = settings.openaiApiKey;
    _geminiApiKeyController.text = settings.geminiApiKey;
  }

  @override
  void dispose() {
    _portController.dispose();
    _openaiApiKeyController.dispose();
    _geminiApiKeyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final settingsProvider = context.watch<SettingsProvider>();
    final mcpServer = context.read<McpServerService>();

    return MacosScaffold(
      backgroundColor: AppTheme.of(context).backgroundLight,
      toolBar: ToolBar(
        title: const Text('Settings'),
        actions: [
          CustomToolbarItem(
            inToolbarBuilder: (context) => Padding(
              padding: const EdgeInsets.only(right: 16),
              child: PushButton(
                controlSize: ControlSize.regular,
                onPressed: () {
                  showMacosAlertDialog(
                    context: context,
                    builder: (context) => MacosAlertDialog(
                      appIcon: const MacosIcon(CupertinoIcons.checkmark_circle),
                      title: const Text('Settings Saved'),
                      message: const Text(
                          'All settings have been saved successfully.'),
                      primaryButton: PushButton(
                        controlSize: ControlSize.large,
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('OK'),
                      ),
                    ),
                  );
                },
                child: const Text('Save Settings'),
              ),
            ),
            inOverflowedBuilder: (context) => PushButton(
              controlSize: ControlSize.regular,
              onPressed: () {
                showMacosAlertDialog(
                  context: context,
                  builder: (context) => MacosAlertDialog(
                    appIcon: const MacosIcon(CupertinoIcons.checkmark_circle),
                    title: const Text('Settings Saved'),
                    message: const Text(
                        'All settings have been saved successfully.'),
                    primaryButton: PushButton(
                      controlSize: ControlSize.large,
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('OK'),
                    ),
                  ),
                );
              },
              child: const Text('Save Settings'),
            ),
          ),
        ],
      ),
      children: [
        ContentArea(
          builder: (context, scrollController) {
            return SingleChildScrollView(
              controller: scrollController,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Appearance',
                    style: AppTheme.headingMedium(context),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('Theme:'),
                      ),
                      MacosPopupButton<ThemeMode>(
                        value: settingsProvider.themeMode,
                        onChanged: (ThemeMode? newMode) {
                          if (newMode != null) {
                            settingsProvider.setThemeMode(newMode);
                          }
                        },
                        items: const [
                          MacosPopupMenuItem<ThemeMode>(
                            value: ThemeMode.system,
                            child: Text('System'),
                          ),
                          MacosPopupMenuItem<ThemeMode>(
                            value: ThemeMode.light,
                            child: Text('Light'),
                          ),
                          MacosPopupMenuItem<ThemeMode>(
                            value: ThemeMode.dark,
                            child: Text('Dark'),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'MCP Server Configuration',
                    style: AppTheme.headingMedium(context),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('Server Status:'),
                      ),
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: mcpServer.isRunning
                              ? AppTheme.of(context).success
                              : AppTheme.of(context).textMuted,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(mcpServer.isRunning ? 'Running' : 'Stopped'),
                      const SizedBox(width: 16),
                      PushButton(
                        controlSize: ControlSize.regular,
                        onPressed: () async {
                          if (mcpServer.isRunning) {
                            await mcpServer.stop();
                            await settingsProvider.setMcpEnabled(false);
                          } else {
                            await mcpServer.start();
                            await settingsProvider.setMcpEnabled(true);
                          }
                          setState(() {});
                        },
                        child: Text(mcpServer.isRunning
                            ? 'Stop Server'
                            : 'Start Server'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('Port:'),
                      ),
                      SizedBox(
                        width: 100,
                        child: MacosTextField(
                          controller: _portController,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      PushButton(
                        controlSize: ControlSize.regular,
                        onPressed: () async {
                          final port = int.tryParse(_portController.text);
                          if (port != null && port > 0 && port < 65536) {
                            await settingsProvider.setMcpPort(port);
                            if (mcpServer.isRunning) {
                              await mcpServer.stop();
                              await mcpServer.start();
                            }
                          }
                        },
                        child: const Text('Apply'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'API Keys',
                    style: AppTheme.headingMedium(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'API keys are used to authenticate AI agents connecting to the MCP server.',
                    style: AppTheme.bodySmall(context),
                  ),
                  const SizedBox(height: 16),
                  PushButton(
                    controlSize: ControlSize.regular,
                    onPressed: () async {
                      final apiKey = await settingsProvider.generateApiKey();
                      if (!context.mounted) return;
                      showMacosAlertDialog(
                        context: context,
                        builder: (context) => MacosAlertDialog(
                          appIcon:
                              const MacosIcon(CupertinoIcons.checkmark_circle),
                          title: const Text('API Key Generated'),
                          message: SelectableText(
                            apiKey,
                            style: const TextStyle(fontFamily: 'monospace'),
                          ),
                          primaryButton: PushButton(
                            controlSize: ControlSize.large,
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: apiKey));
                              Navigator.of(context).pop();
                            },
                            child: const Text('Copy & Close'),
                          ),
                        ),
                      );
                    },
                    child: const Text('Generate New API Key'),
                  ),
                  const SizedBox(height: 16),
                  if (settingsProvider.apiKeys.isNotEmpty) ...[
                    const Text(
                      'Active API Keys:',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    ...settingsProvider.apiKeys.map((key) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          children: [
                            Expanded(
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: AppTheme.of(context).backgroundSidebar,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  key,
                                  style: TextStyle(
                                      fontFamily: 'monospace',
                                      fontSize: 11,
                                      color: AppTheme.of(context).textPrimary),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            MacosIconButton(
                              icon: const MacosIcon(
                                  CupertinoIcons.doc_on_clipboard),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: key));
                              },
                            ),
                            MacosIconButton(
                              icon: const MacosIcon(CupertinoIcons.trash),
                              onPressed: () async {
                                final confirmed =
                                    await showMacosAlertDialog<bool>(
                                  context: context,
                                  builder: (context) => MacosAlertDialog(
                                    appIcon: const MacosIcon(CupertinoIcons
                                        .exclamationmark_triangle),
                                    title: const Text('Delete API Key'),
                                    message: const Text(
                                        'Are you sure you want to delete this API key? AI agents using this key will no longer be able to connect.'),
                                    primaryButton: PushButton(
                                      controlSize: ControlSize.large,
                                      onPressed: () =>
                                          Navigator.of(context).pop(true),
                                      child: const Text('Delete'),
                                    ),
                                    secondaryButton: PushButton(
                                      controlSize: ControlSize.large,
                                      secondary: true,
                                      onPressed: () =>
                                          Navigator.of(context).pop(false),
                                      child: const Text('Cancel'),
                                    ),
                                  ),
                                );
                                if (confirmed == true) {
                                  await settingsProvider.removeApiKey(key);
                                }
                              },
                            ),
                          ],
                        ),
                      );
                    }),
                  ],
                  const SizedBox(height: 32),
                  Text(
                    'LLM Configuration',
                    style: AppTheme.headingMedium(context),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Configure AI providers for image analysis (OCR, component detection, design insights).',
                    style: AppTheme.bodySmall(context),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('AI Provider:'),
                      ),
                      MacosPopupButton<LlmProvider>(
                        value: settingsProvider.llmProvider,
                        onChanged: (LlmProvider? newProvider) {
                          if (newProvider != null) {
                            settingsProvider.setLlmProvider(newProvider);
                          }
                        },
                        items: LlmProvider.values.map((LlmProvider provider) {
                          return MacosPopupMenuItem<LlmProvider>(
                            value: provider,
                            child: Text(provider == LlmProvider.openai
                                ? 'OpenAI'
                                : 'Google Gemini'),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('OpenAI API Key:'),
                      ),
                      Expanded(
                        child: MacosTextField(
                          controller: _openaiApiKeyController,
                          placeholder: 'sk-...',
                          obscureText: true,
                          onChanged: (value) {
                            settingsProvider.setOpenaiApiKey(value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('OpenAI Model:'),
                      ),
                      SizedBox(
                        width: 200,
                        child: MacosPopupButton<String>(
                          value: settingsProvider.openaiModel,
                          onChanged: (String? newModel) {
                            if (newModel != null) {
                              settingsProvider.setOpenaiModel(newModel);
                            }
                          },
                          items: const [
                            MacosPopupMenuItem<String>(
                              value: 'gpt-4o',
                              child: Text('GPT-4o'),
                            ),
                            MacosPopupMenuItem<String>(
                              value: 'gpt-4o-mini',
                              child: Text('GPT-4o Mini'),
                            ),
                            MacosPopupMenuItem<String>(
                              value: 'gpt-4.1-mini',
                              child: Text('GPT-4.1 Mini'),
                            ),
                            MacosPopupMenuItem<String>(
                              value: 'gpt-4-turbo',
                              child: Text('GPT-4 Turbo'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('Gemini API Key:'),
                      ),
                      Expanded(
                        child: MacosTextField(
                          controller: _geminiApiKeyController,
                          placeholder: 'AIza...',
                          obscureText: true,
                          onChanged: (value) {
                            settingsProvider.setGeminiApiKey(value);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const SizedBox(
                        width: 120,
                        child: Text('Gemini Model:'),
                      ),
                      SizedBox(
                        width: 200,
                        child: MacosPopupButton<String>(
                          value: settingsProvider.geminiModel,
                          onChanged: (String? newModel) {
                            if (newModel != null) {
                              settingsProvider.setGeminiModel(newModel);
                            }
                          },
                          items: const [
                            MacosPopupMenuItem<String>(
                              value: 'gemini-1.5-flash',
                              child: Text('Gemini 1.5 Flash'),
                            ),
                            MacosPopupMenuItem<String>(
                              value: 'gemini-2.0-flash',
                              child: Text('Gemini 2.0 Flash'),
                            ),
                            MacosPopupMenuItem<String>(
                              value: 'gemini-2.5-flash',
                              child: Text('Gemini 2.5 Flash'),
                            ),
                            MacosPopupMenuItem<String>(
                              value: 'gemini-2.5-pro',
                              child: Text('Gemini 2.5 Pro'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Danger Zone',
                    style: AppTheme.headingMedium(context)
                        .copyWith(color: AppTheme.of(context).error),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Permanently delete all app data, screenshots, and files. This action cannot be undone.',
                    style: AppTheme.bodySmall(context),
                  ),
                  const SizedBox(height: 16),
                  PushButton(
                    controlSize: ControlSize.regular,
                    onPressed: () async {
                      final confirmed = await showMacosAlertDialog<bool>(
                        context: context,
                        builder: (context) => MacosAlertDialog(
                          appIcon: const MacosIcon(
                              CupertinoIcons.exclamationmark_triangle),
                          title: const Text('Clear All Data?'),
                          message: const Text(
                              'This will permanently delete all screenshots, files, and reset the app to its initial state. This cannot be undone.'),
                          primaryButton: PushButton(
                            controlSize: ControlSize.large,
                            onPressed: () => Navigator.of(context).pop(true),
                            child: const Text('Clear All Data'),
                          ),
                          secondaryButton: PushButton(
                            controlSize: ControlSize.large,
                            secondary: true,
                            onPressed: () => Navigator.of(context).pop(false),
                            child: const Text('Cancel'),
                          ),
                        ),
                      );

                      if (confirmed == true && context.mounted) {
                        try {
                          final dbService = DatabaseService();
                          final fileService = FileStorageService();

                          await dbService.clearAllData();
                          await fileService.clearAllFiles();

                          if (!context.mounted) return;
                          showMacosAlertDialog(
                            context: context,
                            builder: (context) => MacosAlertDialog(
                              appIcon: const MacosIcon(
                                  CupertinoIcons.checkmark_circle),
                              title: const Text('Data Cleared'),
                              message: const Text(
                                  'All screenshots and files have been permanently deleted.'),
                              primaryButton: PushButton(
                                controlSize: ControlSize.large,
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('OK'),
                              ),
                            ),
                          );
                        } catch (e) {
                          if (!context.mounted) return;
                          showMacosAlertDialog(
                            context: context,
                            builder: (context) => MacosAlertDialog(
                              appIcon: const MacosIcon(
                                  CupertinoIcons.exclamationmark_circle),
                              title: const Text('Error'),
                              message: Text('Failed to clear data: $e'),
                              primaryButton: PushButton(
                                controlSize: ControlSize.large,
                                onPressed: () => Navigator.of(context).pop(),
                                child: const Text('OK'),
                              ),
                            ),
                          );
                        }
                      }
                    },
                    child: const Text('Clear All Data & Reset App'),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}
