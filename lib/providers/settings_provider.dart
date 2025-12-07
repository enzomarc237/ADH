import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

enum LlmProvider { openai, gemini }

class SettingsProvider extends ChangeNotifier {
  static const String _mcpPortKey = 'mcp_server_port';
  static const String _mcpEnabledKey = 'mcp_server_enabled';
  static const String _apiKeysKey = 'mcp_api_keys';

  // LLM Settings
  static const String _llmProviderKey = 'llm_provider';
  static const String _openaiApiKeyKey = 'openai_api_key';
  static const String _geminiApiKeyKey = 'gemini_api_key';
  static const String _openaiModelKey = 'openai_model';
  static const String _geminiModelKey = 'gemini_model';

  int _mcpPort = 8080;
  bool _mcpEnabled = false;
  List<String> _apiKeys = [];

  // LLM Settings
  LlmProvider _llmProvider = LlmProvider.openai;
  String _openaiApiKey = '';
  String _geminiApiKey = '';
  String _openaiModel = 'gpt-4o';
  String _geminiModel = 'gemini-1.5-flash';

  int get mcpPort => _mcpPort;
  bool get mcpEnabled => _mcpEnabled;
  List<String> get apiKeys => _apiKeys;

  // LLM Getters
  LlmProvider get llmProvider => _llmProvider;
  String get openaiApiKey => _openaiApiKey;
  String get geminiApiKey => _geminiApiKey;
  String get openaiModel => _openaiModel;
  String get geminiModel => _geminiModel;

  String get currentApiKey =>
      _llmProvider == LlmProvider.openai ? _openaiApiKey : _geminiApiKey;
  String get currentModel =>
      _llmProvider == LlmProvider.openai ? _openaiModel : _geminiModel;

  // Theme Settings
  static const String _themeModeKey = 'theme_mode';
  ThemeMode _themeMode = ThemeMode.system;

  ThemeMode get themeMode => _themeMode;

  SettingsProvider() {
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    _mcpPort = prefs.getInt(_mcpPortKey) ?? 8080;
    _mcpEnabled = prefs.getBool(_mcpEnabledKey) ?? false;
    _apiKeys = prefs.getStringList(_apiKeysKey) ?? [];

    // Load LLM settings
    final llmProviderIndex = prefs.getInt(_llmProviderKey) ?? 0;
    _llmProvider = LlmProvider.values[llmProviderIndex];
    _openaiApiKey = prefs.getString(_openaiApiKeyKey) ?? '';
    _geminiApiKey = prefs.getString(_geminiApiKeyKey) ?? '';
    _openaiModel = prefs.getString(_openaiModelKey) ?? 'gpt-4o';
    _geminiModel = prefs.getString(_geminiModelKey) ?? 'gemini-1.5-flash';

    // Load Theme settings
    final themeModeIndex =
        prefs.getInt(_themeModeKey) ?? 0; // Default to system (0)
    // ThemeMode.system is usually index 0, light 1, dark 2.
    // Let's ensure we map correctly.
    // ThemeMode.system (0), ThemeMode.light (1), ThemeMode.dark (2)
    if (themeModeIndex >= 0 && themeModeIndex < ThemeMode.values.length) {
      _themeMode = ThemeMode.values[themeModeIndex];
    } else {
      _themeMode = ThemeMode.system;
    }

    notifyListeners();
  }

  Future<void> setMcpPort(int port) async {
    _mcpPort = port;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_mcpPortKey, port);
    notifyListeners();
  }

  Future<void> setMcpEnabled(bool enabled) async {
    _mcpEnabled = enabled;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_mcpEnabledKey, enabled);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_themeModeKey, mode.index);
    notifyListeners();
  }

  Future<String> generateApiKey() async {
    final apiKey = const Uuid().v4();
    _apiKeys.add(apiKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_apiKeysKey, _apiKeys);
    notifyListeners();
    return apiKey;
  }

  Future<void> removeApiKey(String apiKey) async {
    _apiKeys.remove(apiKey);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_apiKeysKey, _apiKeys);
    notifyListeners();
  }

  bool isValidApiKey(String apiKey) {
    return _apiKeys.contains(apiKey);
  }

  // LLM Setters
  Future<void> setLlmProvider(LlmProvider provider) async {
    _llmProvider = provider;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_llmProviderKey, provider.index);
    notifyListeners();
  }

  Future<void> setOpenaiApiKey(String apiKey) async {
    _openaiApiKey = apiKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openaiApiKeyKey, apiKey);
    notifyListeners();
  }

  Future<void> setGeminiApiKey(String apiKey) async {
    _geminiApiKey = apiKey;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_geminiApiKeyKey, apiKey);
    notifyListeners();
  }

  Future<void> setOpenaiModel(String model) async {
    _openaiModel = model;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_openaiModelKey, model);
    notifyListeners();
  }

  Future<void> setGeminiModel(String model) async {
    _geminiModel = model;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_geminiModelKey, model);
    notifyListeners();
  }
}
