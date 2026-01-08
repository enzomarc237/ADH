import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../services/mcp_server_service.dart';
import '../services/database_service.dart';
import '../services/llm_service.dart';
import 'settings_notifier_provider.dart';
import 'screenshot_providers.dart';

class McpServerNotifier extends AsyncNotifier<bool> {
  late McpServerService _mcpServerService;

  @override
  Future<bool> build() async {
    final databaseService = ref.watch(databaseServiceProvider);
    final llmService = ref.watch(llmServiceProvider);

    _mcpServerService = McpServerService(
      databaseService: databaseService,
      ref: ref,
      llmService: llmService,
    );
    return _mcpServerService.isRunning;
  }

  Future<void> startServer() async {
    state = const AsyncLoading();
    try {
      await _mcpServerService.start();
      state = AsyncData(_mcpServerService.isRunning);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }

  Future<void> stopServer() async {
    state = const AsyncLoading();
    try {
      await _mcpServerService.stop();
      state = AsyncData(_mcpServerService.isRunning);
    } catch (e, st) {
      state = AsyncError(e, st);
    }
  }
}

final mcpServerNotifierProvider =
    AsyncNotifierProvider<McpServerNotifier, bool>(
  () => McpServerNotifier(),
);
