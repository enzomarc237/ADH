import 'dart:convert';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_gemini/flutter_gemini.dart';
import '../providers/settings_notifier_provider.dart';

class LlmService {
  final SettingsNotifier _settingsNotifier;
  final String _openaiBaseUrl = 'https://api.openai.com/v1';
  final String _openrouterBaseUrl = 'https://openrouter.ai/api/v1';

  LlmService(this._settingsNotifier);

  String _extractJsonFromMarkdown(String response) {
    // Check if response contains markdown code blocks
    final jsonBlockRegex = RegExp(r'```(?:json)?\s*\n?([\s\S]*?)\n?\s*```');
    final match = jsonBlockRegex.firstMatch(response);

    if (match != null && match.groupCount >= 1) {
      return match.group(1)?.trim() ?? response;
    }

    // If no markdown code blocks found, return as-is
    return response;
  }

  Future<String> analyzeImageForOcr(String imagePath) async {
    const prompt = '''
Analyze this image and extract all visible text. Return only the extracted text without any additional formatting or explanations.
If no text is found, return an empty string.
''';

    return _analyzeImage(imagePath, prompt);
  }

  Future<List<Map<String, dynamic>>> analyzeImageForComponents(
      String imagePath) async {
    const prompt = '''
Analyze this UI screenshot and identify all visible UI components. For each component, provide:
- type: (button, input, text, image, icon, card, list, navigation, etc.)
- label: descriptive text or accessibility label
- position: relative position (top-left, center, bottom-right, etc.)
- size: estimated size (small, medium, large)
- style: brief description of visual appearance

Return the result as a JSON array of objects with these properties.
If no components are identified, return an empty array.
''';

    final response = await _analyzeImage(imagePath, prompt);

    try {
      // Extract JSON from markdown code blocks if present
      final cleanResponse = _extractJsonFromMarkdown(response);
      final decoded = jsonDecode(cleanResponse);
      if (decoded is List) {
        return List<Map<String, dynamic>>.from(decoded);
      }
      return [];
    } catch (e) {
      debugPrint('Failed to parse UI components response: $e');
      return [];
    }
  }

  Future<Map<String, dynamic>> analyzeImageForTypography(
      String imagePath) async {
    const prompt = '''
Analyze this image and identify typography information. Look for:
- Font families used
- Font sizes (estimate in pixels)
- Font weights (light, regular, bold, etc.)
- Text colors (in hex format)
- Line heights or spacing
- Text hierarchy (headings, body text, captions, etc.)

Return the result as a JSON object with an array called "typography" containing typography information.
If no typography is identified, return an empty array for "typography".
''';

    final response = await _analyzeImage(imagePath, prompt);

    try {
      // Extract JSON from markdown code blocks if present
      final cleanResponse = _extractJsonFromMarkdown(response);
      final decoded = jsonDecode(cleanResponse);
      if (decoded is Map && decoded.containsKey('typography')) {
        return Map<String, dynamic>.from(decoded);
      }
      return {'typography': []};
    } catch (e) {
      debugPrint('Failed to parse typography response: $e');
      return {'typography': []};
    }
  }

  Future<Map<String, dynamic>> analyzeImageForDesignInsights(
      String imagePath) async {
    const prompt = '''
Analyze this UI design screenshot and provide design insights including:
- Overall design style (minimalist, material design, custom, etc.)
- Color scheme description
- Layout approach (grid-based, free-form, etc.)
- Key design patterns used
- Potential improvements or observations
- Target audience suggestions
- Accessibility analysis (contrast issues, touch target sizes, etc.)
- Likely design system (Material Design, Cupertino, Fluent, etc.)

Return the result as a JSON object with keys: "design_style", "color_scheme", "layout_approach", "design_patterns", "insights", "target_audience", "accessibility_analysis", "design_system".
''';

    final response = await _analyzeImage(imagePath, prompt);

    try {
      // Extract JSON from markdown code blocks if present
      final cleanResponse = _extractJsonFromMarkdown(response);
      final decoded = jsonDecode(cleanResponse);
      if (decoded is Map) {
        return Map<String, dynamic>.from(decoded);
      }
      return {};
    } catch (e) {
      debugPrint('Failed to parse design insights response: $e');
      return {};
    }
  }

  Future<Map<String, String>> analyzeImageForTitleAndSummary(
      String imagePath) async {
    const prompt = '''
Analyze this UI screenshot and generate a concise title and a brief description.
- Title: A short, descriptive name for the screen (e.g., "Login Screen", "Dashboard", "Settings Page"). Max 5-6 words.
- Description: A brief summary of the screen's purpose and key elements. Max 2-3 sentences.

Return the result as a JSON object with keys: "title" and "description".
''';

    final response = await _analyzeImage(imagePath, prompt);

    try {
      final cleanResponse = _extractJsonFromMarkdown(response);
      final decoded = jsonDecode(cleanResponse);
      if (decoded is Map) {
        return {
          'title': decoded['title']?.toString() ?? '',
          'description': decoded['description']?.toString() ?? '',
        };
      }
      return {'title': '', 'description': ''};
    } catch (e) {
      debugPrint('Failed to parse title/summary response: $e');
      return {'title': '', 'description': ''};
    }
  }

  Future<List<String>> analyzeImageForTags(String imagePath) async {
    const prompt = '''
Analyze this UI screenshot and generate a list of relevant tags.
Consider the following categories for tags:
- UI Style (e.g., "Minimalist", "Dark Mode", "Material Design")
- Screen Type (e.g., "Login", "Dashboard", "Profile", "Settings")
- Components (e.g., "Charts", "Forms", "Navigation", "Cards")
- Industry/Domain (e.g., "Finance", "Social", "E-commerce", "Health")

Return the result as a JSON object with a key "tags" containing an array of strings.
Example: {"tags": ["Dashboard", "Dark Mode", "Finance", "Charts"]}
''';

    final response = await _analyzeImage(imagePath, prompt);

    try {
      final cleanResponse = _extractJsonFromMarkdown(response);
      final decoded = jsonDecode(cleanResponse);
      if (decoded is Map && decoded.containsKey('tags')) {
        final tagsList = decoded['tags'];
        if (tagsList is List) {
          return tagsList.map((e) => e.toString()).toList();
        }
      }
      return [];
    } catch (e) {
      debugPrint('Failed to parse tags response: $e');
      return [];
    }
  }

  Future<String> _analyzeImage(String imagePath, String prompt) async {
    final file = File(imagePath);
    if (!file.existsSync()) {
      throw Exception('Image file does not exist: $imagePath');
    }

    final provider = _settingsNotifier.llmProvider;
    final apiKey = _settingsNotifier.currentApiKey;
    final model = _settingsNotifier.currentModel;

    if (apiKey.isEmpty) {
      throw Exception('API key not configured for ${provider.name}');
    }

    // Validate API key format
    if (provider == LlmProvider.openai && !apiKey.startsWith('sk-')) {
      throw Exception(
          'Invalid OpenAI API key format. Key should start with "sk-"');
    }
    if (provider == LlmProvider.gemini && !apiKey.startsWith('AIza')) {
      throw Exception(
          'Invalid Gemini API key format. Key should start with "AIza"');
    }

    switch (provider) {
      case LlmProvider.openai:
        return _analyzeWithOpenAI(file, prompt, apiKey, model);
      case LlmProvider.gemini:
        return _analyzeWithGemini(file, prompt, apiKey, model);
      case LlmProvider.openrouter:
        return _analyzeWithOpenRouter(file, prompt, apiKey, model);
    }
  }

  Future<String> _analyzeWithOpenAI(
      File file, String prompt, String apiKey, String model) async {
    try {
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final url = Uri.parse('$_openaiBaseUrl/chat/completions');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
      };

      final body = jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/png;base64,$base64Image'}
              }
            ]
          }
        ],
        'max_tokens': 2000,
        'temperature': 0.1,
      });

      final response = await http.post(url, headers: headers, body: body);

      debugPrint('OpenAI API Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices']?[0]?['message']?['content'] ?? '';
      } else {
        throw Exception(
            'OpenAI API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('OpenAI API Error: $e');
      rethrow;
    }
  }

  Future<String> _analyzeWithGemini(
      File file, String prompt, String apiKey, String model) async {
    try {
      Gemini.init(apiKey: apiKey);

      final gemini = Gemini.instance;
      final bytes = await file.readAsBytes();

      final response = await gemini.prompt(
        parts: [
          Part.text(prompt),
          Part.bytes(bytes),
        ],
        model: model,
      );

      if (response?.output?.isNotEmpty == true) {
        return response!.output!;
      }

      throw Exception('No response received from Gemini');
    } catch (e) {
      debugPrint('Gemini API Error: $e');
      rethrow;
    }
  }

  Future<String> _analyzeWithOpenRouter(
      File file, String prompt, String apiKey, String model) async {
    try {
      final bytes = await file.readAsBytes();
      final base64Image = base64Encode(bytes);

      final url = Uri.parse('$_openrouterBaseUrl/chat/completions');
      final headers = {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer $apiKey',
        'HTTP-Referer': 'https://github.com/code-yeongyu/adh',
        'X-Title': 'AI Design Inspiration Hub',
      };

      final body = jsonEncode({
        'model': model,
        'messages': [
          {
            'role': 'user',
            'content': [
              {'type': 'text', 'text': prompt},
              {
                'type': 'image_url',
                'image_url': {'url': 'data:image/png;base64,$base64Image'}
              }
            ]
          }
        ],
        'max_tokens': 2000,
        'temperature': 0.1,
      });

      final response = await http.post(url, headers: headers, body: body);

      debugPrint('OpenRouter API Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices']?[0]?['message']?['content'] ?? '';
      } else {
        throw Exception(
            'OpenRouter API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      debugPrint('OpenRouter API Error: $e');
      rethrow;
    }
  }

  Future<List<String>> fetchAvailableModels() async {
    final provider = _settingsNotifier.llmProvider;
    final apiKey = _settingsNotifier.currentApiKey;

    if (apiKey.isEmpty) return [];

    try {
      switch (provider) {
        case LlmProvider.openai:
          final response = await http.get(
            Uri.parse('$_openaiBaseUrl/models'),
            headers: {'Authorization': 'Bearer $apiKey'},
          );
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final List models = data['data'];
            return models
                .map((m) => m['id'].toString())
                .where((id) => id.contains('gpt-4') || id.contains('gpt-3.5'))
                .toList();
          }
          break;
        case LlmProvider.gemini:
          final response = await http.get(
            Uri.parse(
                'https://generativelanguage.googleapis.com/v1beta/models?key=$apiKey'),
          );
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final List models = data['models'];
            return models
                .map((m) => m['name'].toString().replaceFirst('models/', ''))
                .where((name) =>
                    name.contains('gemini-1.5') || name.contains('gemini-2.0'))
                .toList();
          }
          // Fallback if API fails
          return ['gemini-1.5-flash', 'gemini-1.5-pro', 'gemini-2.0-flash'];
        case LlmProvider.openrouter:
          final response = await http.get(
            Uri.parse('$_openrouterBaseUrl/models'),
            headers: {'Authorization': 'Bearer $apiKey'},
          );
          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            final List models = data['data'];
            return models.map((m) => m['id'].toString()).toList();
          }
          break;
      }
    } catch (e) {
      debugPrint('Error fetching models: $e');
    }
    return [];
  }

  Future<bool> testConnection() async {
    try {
      final apiKey = _settingsNotifier.currentApiKey;

      if (apiKey.isEmpty) {
        return false;
      }

      // Basic API key format validation
      switch (_settingsNotifier.llmProvider) {
        case LlmProvider.openai:
          return apiKey.startsWith('sk-');
        case LlmProvider.gemini:
          return apiKey.startsWith('AIza');
        case LlmProvider.openrouter:
          return apiKey.startsWith(
              'sk-or-'); // OpenRouter keys typically start with sk-or-
      }
    } catch (e) {
      return false;
    }
  }
}
