import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../services/llm_service.dart';

enum LlmProvider { openai, gemini, openrouter }

class SettingsNotifier extends AsyncNotifier<void> {
  static const String _mcpPortKey = 'mcp_server_port';
  static const String _mcpEnabledKey = 'mcp_server_enabled';
  static const String _apiKeysKey = 'mcp_api_keys';

  // LLM Settings
  static const String _llmProviderKey = 'llm_provider';
  static const String _openaiApiKeyKey = 'openai_api_key';
  static const String _geminiApiKeyKey = 'gemini_api_key';
  static const String _openrouterApiKeyKey = 'openrouter_api_key';
  static const String _openaiModelKey = 'openai_model';
  static const String _geminiModelKey = 'gemini_model';
  static const String _openrouterModelKey = 'openrouter_model';

  // Model Lists (Cached)
  static const String _openaiModelListKey = 'openai_model_list';
  static const String _geminiModelListKey = 'gemini_model_list';
  static const String _openrouterModelListKey = 'openrouter_model_list';

  // Theme Settings
  static const String _themeModeKey = 'theme_mode';

  late SharedPreferences _prefs;

  @override
  Future<void> build() async {
    state = const AsyncLoading();
    _prefs = await SharedPreferences.getInstance();
    _loadSettings();
    state = const AsyncData(null);
  }

  void _loadSettings() {
    _mcpPort = _prefs.getInt(_mcpPortKey) ?? 8080;
    _mcpEnabled = _prefs.getBool(_mcpEnabledKey) ?? false;
    _apiKeys = _prefs.getStringList(_apiKeysKey) ?? [];

    // Load LLM settings
    final llmProviderIndex = _prefs.getInt(_llmProviderKey) ?? 0;
    _llmProvider = LlmProvider.values[llmProviderIndex];
    _openaiApiKey = _prefs.getString(_openaiApiKeyKey) ?? '';
    _geminiApiKey = _prefs.getString(_geminiApiKeyKey) ?? '';
    _openrouterApiKey = _prefs.getString(_openrouterApiKeyKey) ?? '';

    _openaiModel = _prefs.getString(_openaiModelKey) ?? 'gpt-4o';
    _geminiModel = _prefs.getString(_geminiModelKey) ?? 'gemini-1.5-flash';
    _openrouterModel = _prefs.getString(_openrouterModelKey) ?? 'openai/gpt-4o';

    // Load Model Lists
    _openaiModelList = _prefs.getStringList(_openaiModelListKey) ??
        ['gpt-4o', 'gpt-4o-mini', 'gpt-4.1-mini', 'gpt-4-turbo'];
    _geminiModelList = _prefs.getStringList(_geminiModelListKey) ??
        [
          'gemini-1.5-flash',
          'gemini-1.5-pro',
          'gemini-2.0-flash',
          'gemini-2.5-flash',
          'gemini-2.5-pro'
        ];
    _openrouterModelList = _prefs.getStringList(_openrouterModelListKey) ??
        ['openai/gpt-4o', 'anthropic/claude-3.5-sonnet'];

    // Load Theme settings
    final themeModeIndex = _prefs.getInt(_themeModeKey) ?? 0;
    if (themeModeIndex >= 0 && themeModeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeModeIndex];
    } else {
      _themeMode = ThemeMode.system;
    }
  }

  // Private fields to hold current settings
  int _mcpPort = 8080;
  bool _mcpEnabled = false;
  List<String> _apiKeys = [];
  LlmProvider _llmProvider = LlmProvider.openai;
  String _openaiApiKey = '';
  String _geminiApiKey = '';
  String _openrouterApiKey = '';
  String _openaiModel = 'gpt-4o';
  String _geminiModel = 'gemini-1.5-flash';
  String _openrouterModel = 'openai/gpt-4o';

  List<String> _openaiModelList = [];
  List<String> _geminiModelList = [];
  List<String> _openrouterModelList = [];

  ThemeMode _themeMode = ThemeMode.system;

  // Getters
  int get mcpPort => _mcpPort;
  bool get mcpEnabled => _mcpEnabled;
  List<String> get apiKeys => _apiKeys;
  LlmProvider get llmProvider => _llmProvider;
  String get openaiApiKey => _openaiApiKey;
  String get geminiApiKey => _geminiApiKey;
  String get openrouterApiKey => _openrouterApiKey;
  String get openaiModel => _openaiModel;
  String get geminiModel => _geminiModel;
  String get openrouterModel => _openrouterModel;

  List<String> get openaiModelList => _openaiModelList;
  List<String> get geminiModelList => _geminiModelList;
  List<String> get openrouterModelList => _openrouterModelList;

  ThemeMode get themeMode => _themeMode;

  String get currentApiKey {
    switch (_llmProvider) {
      case LlmProvider.openai:
        return _openaiApiKey;
      case LlmProvider.gemini:
        return _geminiApiKey;
      case LlmProvider.openrouter:
        return _openrouterApiKey;
    }
  }

  String get currentModel {
    switch (_llmProvider) {
      case LlmProvider.openai:
        return _openaiModel;
      case LlmProvider.gemini:
        return _geminiModel;
      case LlmProvider.openrouter:
        return _openrouterModel;
    }
  }

  List<String> get currentModelList {
    switch (_llmProvider) {
      case LlmProvider.openai:
        return _openaiModelList;
      case LlmProvider.gemini:
        return _geminiModelList;
      case LlmProvider.openrouter:
        return _openrouterModelList;
    }
  }

  // Setters
  Future<void> setMcpPort(int port) async {
    _mcpPort = port;
    await _prefs.setInt(_mcpPortKey, port);
    ref.notifyListeners();
  }

  Future<void> setMcpEnabled(bool enabled) async {
    _mcpEnabled = enabled;
    await _prefs.setBool(_mcpEnabledKey, enabled);
    ref.notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    await _prefs.setInt(_themeModeKey, mode.index);
    ref.notifyListeners();
  }

  Future<String> generateApiKey() async {
    final apiKey = const Uuid().v4();
    _apiKeys.add(apiKey);
    await _prefs.setStringList(_apiKeysKey, _apiKeys);
    ref.notifyListeners();
    return apiKey;
  }

  Future<void> removeApiKey(String apiKey) async {
    _apiKeys.remove(apiKey);
    await _prefs.setStringList(_apiKeysKey, _apiKeys);
    ref.notifyListeners();
  }

  bool isValidApiKey(String apiKey) {
    return _apiKeys.contains(apiKey);
  }

  Future<void> setLlmProvider(LlmProvider provider) async {
    _llmProvider = provider;
    await _prefs.setInt(_llmProviderKey, provider.index);
    ref.notifyListeners();
  }

  Future<void> setOpenaiApiKey(String apiKey) async {
    _openaiApiKey = apiKey;
    await _prefs.setString(_openaiApiKeyKey, apiKey);
    ref.notifyListeners();
  }

  Future<void> setGeminiApiKey(String apiKey) async {
    _geminiApiKey = apiKey;
    await _prefs.setString(_geminiApiKeyKey, apiKey);
    ref.notifyListeners();
  }

  Future<void> setOpenrouterApiKey(String apiKey) async {
    _openrouterApiKey = apiKey;
    await _prefs.setString(_openrouterApiKeyKey, apiKey);
    ref.notifyListeners();
  }

  Future<void> setOpenaiModel(String model) async {
    _openaiModel = model;
    await _prefs.setString(_openaiModelKey, model);
    ref.notifyListeners();
  }

  Future<void> setGeminiModel(String model) async {
    _geminiModel = model;
    await _prefs.setString(_geminiModelKey, model);
    ref.notifyListeners();
  }

  Future<void> setOpenrouterModel(String model) async {
    _openrouterModel = model;
    await _prefs.setString(_openrouterModelKey, model);
    ref.notifyListeners();
  }

  Future<void> refreshModelList(List<String> models) async {
    switch (_llmProvider) {
      case LlmProvider.openai:
        _openaiModelList = models;
        await _prefs.setStringList(_openaiModelListKey, models);
        break;
      case LlmProvider.gemini:
        _geminiModelList = models;
        await _prefs.setStringList(_geminiModelListKey, models);
        break;
      case LlmProvider.openrouter:
        _openrouterModelList = models;
        await _prefs.setStringList(_openrouterModelListKey, models);
        break;
    }
    ref.notifyListeners();
  }
}

final settingsNotifierProvider = AsyncNotifierProvider<SettingsNotifier, void>(
  () => SettingsNotifier(),
);
