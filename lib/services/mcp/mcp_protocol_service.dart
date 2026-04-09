import 'dart:async';
import 'dart:convert';
import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;
import 'package:stream_channel/stream_channel.dart';
import 'package:uuid/uuid.dart';
import '../../repositories/screenshot_repository.dart';
import '../llm_service.dart';
import 'mcp_tools.dart';
import 'mcp_resources.dart';
import 'mcp_ai_service.dart';
import 'mcp_analytics.dart';

/// Enhanced MCP Protocol Service
///
/// Provides JSON-RPC 2.0 protocol handling for MCP connections
/// with support for tools, resources, prompts, and analytics.
class McpProtocolService {
  final ScreenshotRepository _repository;
  final McpToolsConfiguration _toolsConfig;
  final McpResources _resources;
  final McpAiService? _aiService;

  final Map<String, StreamChannel<String>> _sessions = {};
  final Map<String, json_rpc.Server> _servers = {};
  final Map<String, StreamController<String>> _sessionControllers = {};

  McpProtocolService(
    this._repository, {
    LlmService? llmService,
    McpToolsConfiguration toolsConfig = McpToolsConfiguration.all,
  })  : _toolsConfig = toolsConfig,
        _resources = McpResources(_repository),
        _aiService =
            llmService != null ? McpAiService(llmService, _repository) : null;

  /// Create a new session with SSE sink
  String createSession(StreamSink<String> sseSink) {
    final sessionId = const Uuid().v4();

    final streamController = StreamController<String>();
    final channel = StreamChannel<String>(
      streamController.stream,
      sseSink,
    );

    _sessions[sessionId] = channel;
    _sessionControllers[sessionId] = streamController;

    final server = json_rpc.Server(channel);
    _registerMethods(server);
    server.listen();
    _servers[sessionId] = server;

    return sessionId;
  }

  /// Create a new session (alias for backward compatibility)
  String createSessionWithSink(StreamSink<String> sseSink) {
    return createSession(sseSink);
  }

  /// Push a message to a session
  void pushMessage(String sessionId, String message) {
    final controller = _sessionControllers[sessionId];
    if (controller != null) {
      controller.add(message);
    }
  }

  /// Close a session
  void closeSession(String sessionId) {
    _sessionControllers[sessionId]?.close();
    _sessionControllers.remove(sessionId);
    _servers.remove(sessionId);
    _sessions.remove(sessionId);
  }

  /// Check if session exists
  bool hasSession(String sessionId) => _servers.containsKey(sessionId);

  /// Get active session count
  int get activeSessionCount => _servers.length;

  void _registerMethods(json_rpc.Server server) {
    // Initialize
    server.registerMethod('initialize', (json_rpc.Parameters params) {
      return {
        'protocolVersion': '2024-11-05',
        'capabilities': {
          'tools': {'listChanged': true},
          'resources': {'subscribe': true, 'listChanged': true},
          'prompts': {'listChanged': false},
          'logging': {},
        },
        'serverInfo': {
          'name': 'ADH MCP Server',
          'version': '2.0.0',
        }
      };
    });

    server.registerMethod('notifications/initialized',
        (json_rpc.Parameters params) {
      return null;
    });

    // Tools
    server.registerMethod('tools/list', _handleToolsList);
    server.registerMethod('tools/call', _handleToolCall);

    // Resources
    server.registerMethod('resources/list', _handleResourcesList);
    server.registerMethod('resources/read', _handleResourceRead);

    // Prompts
    server.registerMethod('prompts/list', _handlePromptsList);
    server.registerMethod('prompts/get', _handlePromptGet);

    // Analytics (custom extension)
    server.registerMethod('adh/analytics', _handleAnalytics);
  }

  /// Handle tools/list request
  Future<Map<String, dynamic>> _handleToolsList(
      json_rpc.Parameters params) async {
    // Filter tools based on configuration
    final enabledTools = McpTools.allTools
        .where((tool) => _toolsConfig.includes(tool['name'] as String))
        .toList();

    return {'tools': enabledTools};
  }

  /// Handle tools/call request
  Future<Map<String, dynamic>> _handleToolCall(
      json_rpc.Parameters params) async {
    final name = params['name'].asString;
    final args = params['arguments'].asMap.cast<String, dynamic>();

    // Check if tool is enabled
    if (!_toolsConfig.includes(name)) {
      return McpError(
        reason: McpFailureReason.invalidInput,
        details: 'Tool "$name" is not enabled',
      ).toToolResult();
    }

    // Execute tool with analytics tracking
    return await trackToolExecution(
      toolName: name,
      execution: () => _executeToolCall(name, args),
      metadata: {'args_keys': args.keys.toList()},
    );
  }

  Future<Map<String, dynamic>> _executeToolCall(
    String name,
    Map<String, dynamic> args,
  ) async {
    switch (name) {
      case 'list_screenshots':
        return await _handleListScreenshots(args);
      case 'get_screenshot_metadata':
        return await _handleGetScreenshotMetadata(args);
      case 'get_design_specifications':
        return await _handleGetDesignSpecifications(args);
      case 'analyze_screenshot_ai':
        return await _handleAnalyzeScreenshotAi(args);
      case 'generate_design_suggestions':
        return await _handleGenerateDesignSuggestions(args);
      case 'search_similar_designs':
        return await _handleSearchSimilarDesigns(args);
      default:
        throw json_rpc.RpcException.methodNotFound(name);
    }
  }

  /// Handle resources/list request
  Future<Map<String, dynamic>> _handleResourcesList(
      json_rpc.Parameters params) async {
    return await _resources.listResources();
  }

  /// Handle resources/read request
  Future<Map<String, dynamic>> _handleResourceRead(
      json_rpc.Parameters params) async {
    final uri = params['uri'].asString;
    return await _resources.readResource(uri);
  }

  /// Handle prompts/list request
  Future<Map<String, dynamic>> _handlePromptsList(
      json_rpc.Parameters params) async {
    return {
      'prompts': [
        {
          'name': 'analyze_design',
          'description':
              'Analyze a design screenshot and provide detailed feedback',
          'arguments': [
            {
              'name': 'screenshot_id',
              'description': 'ID of the screenshot to analyze',
              'required': true,
            },
            {
              'name': 'focus',
              'description': 'Specific area to focus on',
              'required': false,
            },
          ],
        },
        {
          'name': 'compare_designs',
          'description': 'Compare two design screenshots',
          'arguments': [
            {
              'name': 'screenshot_id_1',
              'description': 'First screenshot ID',
              'required': true,
            },
            {
              'name': 'screenshot_id_2',
              'description': 'Second screenshot ID',
              'required': true,
            },
          ],
        },
        {
          'name': 'design_recommendations',
          'description':
              'Get personalized design recommendations based on library',
          'arguments': [
            {
              'name': 'style_preference',
              'description': 'Preferred design style',
              'required': false,
            },
          ],
        },
      ],
    };
  }

  /// Handle prompts/get request
  Future<Map<String, dynamic>> _handlePromptGet(
      json_rpc.Parameters params) async {
    final name = params['name'].asString;
    final arguments = params['arguments'].asMapOr({}).cast<String, String>();

    switch (name) {
      case 'analyze_design':
        final screenshotId = arguments['screenshot_id'] ?? '';
        final focus = arguments['focus'];
        return {
          'description': 'Analyze design screenshot',
          'messages': [
            {
              'role': 'user',
              'content': {
                'type': 'text',
                'text': '''
Please analyze the design screenshot with ID: $screenshotId

${focus != null ? 'Focus particularly on: $focus' : 'Provide a comprehensive analysis covering:'}
1. Visual hierarchy and layout
2. Color scheme and harmony
3. Typography choices
4. Component consistency
5. Accessibility considerations
6. Improvement suggestions

Use the get_screenshot_metadata and get_design_specifications tools to gather information.
''',
              },
            },
          ],
        };

      case 'compare_designs':
        final id1 = arguments['screenshot_id_1'] ?? '';
        final id2 = arguments['screenshot_id_2'] ?? '';
        return {
          'description': 'Compare two designs',
          'messages': [
            {
              'role': 'user',
              'content': {
                'type': 'text',
                'text': '''
Compare these two design screenshots:
- Screenshot 1: $id1
- Screenshot 2: $id2

Analyze and compare:
1. Layout and structure
2. Color usage
3. Typography
4. Component patterns
5. Overall feel and style

Provide a detailed comparison with pros and cons of each approach.
''',
              },
            },
          ],
        };

      case 'design_recommendations':
        final style = arguments['style_preference'];
        return {
          'description': 'Design recommendations',
          'messages': [
            {
              'role': 'user',
              'content': {
                'type': 'text',
                'text': '''
Based on the screenshot library, provide design recommendations.
${style != null ? 'Style preference: $style' : ''}

Use the list_screenshots tool to explore available designs and suggest:
1. Common successful patterns in the library
2. Design trends observed
3. Recommended color palettes
4. Typography pairings
5. Layout best practices
''',
              },
            },
          ],
        };

      default:
        return {
          'error': 'Prompt not found: $name',
        };
    }
  }

  /// Handle custom analytics endpoint
  Future<Map<String, dynamic>> _handleAnalytics(
      json_rpc.Parameters params) async {
    return {
      'content': [
        {
          'type': 'text',
          'text': jsonEncode(McpAnalytics().getSummary()),
        }
      ],
    };
  }

  // === Tool Handlers ===

  Future<Map<String, dynamic>> _handleListScreenshots(
      Map<String, dynamic> args) async {
    final limit = args['limit'] as int? ?? 20;
    final offset = args['offset'] as int? ?? 0;
    final titleQuery = args['title_query'] as String?;
    final tag = args['tag'] as String?;
    final tags = tag != null ? [tag] : null;
    final favoritesOnly = args['favorites_only'] as bool? ?? false;

    var screenshots = await _repository.getAllScreenshots(
      limit: favoritesOnly ? 1000 : limit, // Get more if filtering favorites
      offset: favoritesOnly ? 0 : offset,
      titleQuery: titleQuery,
      tags: tags,
    );

    // Filter favorites in code since repository doesn't support favoritesOnly
    if (favoritesOnly) {
      screenshots = screenshots
          .where((s) => s.isFavorite)
          .skip(offset)
          .take(limit)
          .toList();
    }

    return {
      'content': [
        {
          'type': 'text',
          'text': jsonEncode({
            'count': screenshots.length,
            'offset': offset,
            'screenshots': screenshots.map((s) => s.toJson()).toList(),
          }),
        }
      ],
    };
  }

  Future<Map<String, dynamic>> _handleGetScreenshotMetadata(
      Map<String, dynamic> args) async {
    final id = args['screenshot_id'] as String;
    final screenshot = await _repository.getScreenshotById(id);

    if (screenshot == null) {
      return McpError(
        reason: McpFailureReason.screenshotNotFound,
        details: id,
      ).toToolResult();
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(screenshot.toJson())}
      ],
    };
  }

  Future<Map<String, dynamic>> _handleGetDesignSpecifications(
      Map<String, dynamic> args) async {
    final id = args['screenshot_id'] as String;
    final specs = await _repository.getDesignSpecification(id);

    if (specs == null) {
      return McpError(
        reason: McpFailureReason.specificationNotFound,
        details: id,
      ).toToolResult();
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(specs.toJson())}
      ],
    };
  }

  Future<Map<String, dynamic>> _handleAnalyzeScreenshotAi(
      Map<String, dynamic> args) async {
    if (_aiService == null) {
      return McpError(
        reason: McpFailureReason.aiServiceUnavailable,
        details: 'LLM service not configured',
      ).toToolResult();
    }

    final screenshotId = args['screenshot_id'] as String;
    final analysisType = args['analysis_type'] as String? ?? 'full';
    final includeSuggestions = args['include_suggestions'] as bool? ?? false;

    final result = await _aiService!.analyzeScreenshot(
      screenshotId: screenshotId,
      analysisType: analysisType,
      includeSuggestions: includeSuggestions,
    );

    if (result['error'] == true) {
      return McpError(
        reason: McpFailureReason.llmError,
        details: result['message'] as String?,
      ).toToolResult();
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(result)}
      ],
    };
  }

  Future<Map<String, dynamic>> _handleGenerateDesignSuggestions(
      Map<String, dynamic> args) async {
    if (_aiService == null) {
      return McpError(
        reason: McpFailureReason.aiServiceUnavailable,
        details: 'LLM service not configured',
      ).toToolResult();
    }

    final screenshotId = args['screenshot_id'] as String;
    final focusArea = args['focus_area'] as String?;
    final maxSuggestions = args['max_suggestions'] as int? ?? 5;

    final result = await _aiService!.generateSuggestions(
      screenshotId: screenshotId,
      focusArea: focusArea,
      maxSuggestions: maxSuggestions,
    );

    if (result['error'] == true) {
      return McpError(
        reason: McpFailureReason.llmError,
        details: result['message'] as String?,
      ).toToolResult();
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(result)}
      ],
    };
  }

  Future<Map<String, dynamic>> _handleSearchSimilarDesigns(
      Map<String, dynamic> args) async {
    if (_aiService == null) {
      return McpError(
        reason: McpFailureReason.aiServiceUnavailable,
        details: 'LLM service not configured',
      ).toToolResult();
    }

    final screenshotId = args['screenshot_id'] as String;
    final similarityType = args['similarity_type'] as String? ?? 'visual';
    final limit = args['limit'] as int? ?? 10;

    final result = await _aiService!.searchSimilarDesigns(
      screenshotId: screenshotId,
      similarityType: similarityType,
      limit: limit,
    );

    if (result['error'] == true) {
      return McpError(
        reason: McpFailureReason.llmError,
        details: result['message'] as String?,
      ).toToolResult();
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(result)}
      ],
    };
  }
}
