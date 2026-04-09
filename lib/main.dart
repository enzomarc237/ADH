import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macos_ui/macos_ui.dart';
import 'package:window_manager/window_manager.dart';
import 'package:tray_manager/tray_manager.dart';

import 'services/tray_manager_handler.dart';
import 'providers/mcp_server_notifier.dart';
import 'providers/settings_notifier_provider.dart';
import 'screens/home_screen.dart';
import 'theme/app_theme.dart';

/// This method initializes macos_window_utils and styles
///  window.
Future<void> _configureMacosWindowUtils() async {
  const config = MacosWindowUtilsConfig(
    toolbarStyle: NSWindowToolbarStyle.expanded,
  );
  await config.apply();
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await _configureMacosWindowUtils();

  // Initialize window manager
  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(1200, 800),
    minimumSize: Size(800, 600),
    center: true,
    // backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
  );
  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // Initialize tray manager
  await trayManager.setIcon(
    'assets/icons/tray_icon.png',
  );
  trayManager.setContextMenu(
    Menu(
      items: [
        MenuItem(
          key: 'show_window',
          label: 'Show Window',
        ),
        MenuItem.separator(),
        MenuItem(
          key: 'quit_app',
          label: 'Quit',
        ),
      ],
    ),
  );

  final trayManagerHandler = TrayManagerHandler();
  trayManager.addListener(trayManagerHandler);

  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(settingsNotifierProvider).when(
          data: (_) => ref.read(settingsNotifierProvider.notifier).themeMode,
          loading: () => ThemeMode.system,
          error: (_, __) => ThemeMode.system,
        );

    return MacosApp(
      title: 'ADH Dashboard',
      theme: AppTheme.getMacosThemeData(Brightness.light),
      darkTheme: AppTheme.getMacosThemeData(Brightness.dark),
      themeMode: themeMode,
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}
