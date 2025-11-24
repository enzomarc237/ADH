import 'dart:async';
import 'dart:convert';
import 'package:json_rpc_2/json_rpc_2.dart' as json_rpc;
import 'package:stream_channel/stream_channel.dart';
import 'package:uuid/uuid.dart';
import '../../repositories/screenshot_repository.dart';

class McpProtocolService {
  final ScreenshotRepository _repository;
  final Map<String, StreamChannel<String>> _sessions = {};
  final Map<String, json_rpc.Server> _servers = {};

  McpProtocolService(this._repository);

  String createSession(StreamSink<String> sseSink) {
    final sessionId = const Uuid().v4();

    // Create a channel for this session
    // The sink sends data to the SSE connection
    // The stream receives data from the POST /messages endpoint
    final streamController = StreamController<String>();
    final channel = StreamChannel<String>(
      streamController.stream,
      sseSink,
    );

    _sessions[sessionId] = channel;

    // Create JSON-RPC server
    final server = json_rpc.Server(channel);
    _registerMethods(server);
    server.listen();
    _servers[sessionId] = server;

    return sessionId;
  }

  void handleMessage(String sessionId, String message) {
    final server = _servers[sessionId];
    if (server != null) {
      // We need to feed this message into the server's input stream
      // But json_rpc.Server takes a StreamChannel.
      // In our setup, we need to manually push the message to the stream expected by the server.
      // Wait, the StreamChannel passed to Server has a stream (input) and sink (output).
      // The 'channel' created above:
      // stream: streamController.stream (This is where server reads from)
      // sink: sseSink (This is where server writes to)

      // So we need to add the message to streamController.
      // But we don't have access to streamController here easily unless we store it.
      // Let's refactor to store the controller.
    }
  }

  // Re-designing session management to properly feed the RPC server
  final Map<String, StreamController<String>> _sessionControllers = {};

  String createSessionWithSink(StreamSink<String> sseSink) {
    final sessionId = const Uuid().v4();
    final controller = StreamController<String>();
    _sessionControllers[sessionId] = controller;

    final channel = StreamChannel<String>(
      controller.stream,
      sseSink,
    );

    final server = json_rpc.Server(channel);
    _registerMethods(server);
    server.listen();
    _servers[sessionId] = server;

    return sessionId;
  }

  void pushMessage(String sessionId, String message) {
    final controller = _sessionControllers[sessionId];
    if (controller != null) {
      controller.add(message);
    }
  }

  void closeSession(String sessionId) {
    _sessionControllers[sessionId]?.close();
    _sessionControllers.remove(sessionId);
    _servers.remove(sessionId);
  }

  void _registerMethods(json_rpc.Server server) {
    server.registerMethod('initialize', (json_rpc.Parameters params) {
      return {
        'protocolVersion': '2024-11-05',
        'capabilities': {
          'tools': {'listChanged': false},
          'resources': {'listChanged': false},
        },
        'serverInfo': {
          'name': 'ADH MCP Server',
          'version': '1.0.0',
        }
      };
    });

    server.registerMethod('notifications/initialized',
        (json_rpc.Parameters params) {
      // Client acknowledged initialization
      return null;
    });

    server.registerMethod('tools/list', (json_rpc.Parameters params) {
      return {
        'tools': [
          {
            'name': 'list_screenshots',
            'description': 'List screenshots with optional filtering',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'limit': {'type': 'integer', 'description': 'Max results'},
                'offset': {
                  'type': 'integer',
                  'description': 'Pagination offset'
                },
                'title_query': {
                  'type': 'string',
                  'description': 'Search query'
                },
                'tag': {'type': 'string', 'description': 'Filter by tag'},
              }
            }
          },
          {
            'name': 'get_screenshot_metadata',
            'description': 'Get metadata for a specific screenshot',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'screenshot_id': {
                  'type': 'string',
                  'description': 'UUID of the screenshot'
                },
              },
              'required': ['screenshot_id']
            }
          },
          {
            'name': 'get_design_specifications',
            'description': 'Get AI-generated design specs for a screenshot',
            'inputSchema': {
              'type': 'object',
              'properties': {
                'screenshot_id': {
                  'type': 'string',
                  'description': 'UUID of the screenshot'
                },
              },
              'required': ['screenshot_id']
            }
          }
        ]
      };
    });

    server.registerMethod('tools/call', (json_rpc.Parameters params) async {
      final name = params['name'].asString;
      final args = params['arguments'].asMap.cast<String, dynamic>();

      switch (name) {
        case 'list_screenshots':
          return await _handleListScreenshots(args);
        case 'get_screenshot_metadata':
          return await _handleGetScreenshotMetadata(args);
        case 'get_design_specifications':
          return await _handleGetDesignSpecifications(args);
        default:
          throw json_rpc.RpcException.methodNotFound(name);
      }
    });
  }

  Future<Map<String, dynamic>> _handleListScreenshots(
      Map<String, dynamic> args) async {
    final limit = args['limit'] as int? ?? 20;
    final offset = args['offset'] as int? ?? 0;
    final titleQuery = args['title_query'] as String?;
    final tag = args['tag'] as String?;
    final tags = tag != null ? [tag] : null;

    final screenshots = await _repository.getAllScreenshots(
      limit: limit,
      offset: offset,
      titleQuery: titleQuery,
      tags: tags,
    );

    return {
      'content': [
        {
          'type': 'text',
          'text': jsonEncode(screenshots.map((s) => s.toJson()).toList())
        }
      ]
    };
  }

  Future<Map<String, dynamic>> _handleGetScreenshotMetadata(
      Map<String, dynamic> args) async {
    final id = args['screenshot_id'] as String;
    final screenshot = await _repository.getScreenshotById(id);

    if (screenshot == null) {
      return {
        'content': [
          {'type': 'text', 'text': 'Screenshot not found'}
        ]
      };
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(screenshot.toJson())}
      ]
    };
  }

  Future<Map<String, dynamic>> _handleGetDesignSpecifications(
      Map<String, dynamic> args) async {
    final id = args['screenshot_id'] as String;
    final specs = await _repository.getDesignSpecification(id);

    if (specs == null) {
      return {
        'content': [
          {'type': 'text', 'text': 'Design specifications not found'}
        ]
      };
    }

    return {
      'content': [
        {'type': 'text', 'text': jsonEncode(specs.toJson())}
      ]
    };
  }
}
