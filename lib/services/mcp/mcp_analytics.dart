/// MCP Analytics & Error Handling
///
/// Provides analytics tracking for MCP tool execution
/// and structured error handling with failure reasons.
library;

import 'dart:async';
import 'package:flutter/foundation.dart';

/// Structured error reasons for MCP operations
enum McpFailureReason {
  screenshotNotFound,
  specificationNotFound,
  invalidInput,
  invalidSchema,
  aiServiceUnavailable,
  llmError,
  rateLimitExceeded,
  timeout,
  sessionNotFound,
  authenticationFailed,
  resourceNotFound,
  internalError,
}

/// Extension for user-friendly error messages
extension McpFailureReasonExt on McpFailureReason {
  String get message {
    switch (this) {
      case McpFailureReason.screenshotNotFound:
        return 'Screenshot not found';
      case McpFailureReason.specificationNotFound:
        return 'Design specification not found';
      case McpFailureReason.invalidInput:
        return 'Invalid input parameters';
      case McpFailureReason.invalidSchema:
        return 'Request does not match expected schema';
      case McpFailureReason.aiServiceUnavailable:
        return 'AI service is currently unavailable';
      case McpFailureReason.llmError:
        return 'LLM service returned an error';
      case McpFailureReason.rateLimitExceeded:
        return 'Rate limit exceeded, please try again later';
      case McpFailureReason.timeout:
        return 'Request timed out';
      case McpFailureReason.sessionNotFound:
        return 'Session not found or expired';
      case McpFailureReason.authenticationFailed:
        return 'Authentication failed';
      case McpFailureReason.resourceNotFound:
        return 'Resource not found';
      case McpFailureReason.internalError:
        return 'Internal server error';
    }
  }

  int get code {
    switch (this) {
      case McpFailureReason.screenshotNotFound:
        return 404;
      case McpFailureReason.specificationNotFound:
        return 404;
      case McpFailureReason.invalidInput:
        return 400;
      case McpFailureReason.invalidSchema:
        return 400;
      case McpFailureReason.aiServiceUnavailable:
        return 503;
      case McpFailureReason.llmError:
        return 502;
      case McpFailureReason.rateLimitExceeded:
        return 429;
      case McpFailureReason.timeout:
        return 408;
      case McpFailureReason.sessionNotFound:
        return 404;
      case McpFailureReason.authenticationFailed:
        return 401;
      case McpFailureReason.resourceNotFound:
        return 404;
      case McpFailureReason.internalError:
        return 500;
    }
  }
}

/// Structured error response for MCP operations
class McpError {
  final McpFailureReason reason;
  final String? details;
  final DateTime timestamp;

  McpError({
    required this.reason,
    this.details,
  }) : timestamp = DateTime.now();

  Map<String, dynamic> toJson() => {
        'isError': true,
        'content': [
          {
            'type': 'text',
            'text': details != null
                ? '${reason.message}: $details'
                : reason.message,
          }
        ],
        'errorCode': reason.code,
        'errorType': reason.name,
      };

  /// Create error response for MCP tool result
  Map<String, dynamic> toToolResult() => {
        'content': [
          {
            'type': 'text',
            'text': details != null
                ? '${reason.message}: $details'
                : reason.message,
          }
        ],
        'isError': true,
      };
}

/// Tool execution event for analytics
class McpToolEvent {
  final String toolName;
  final Duration duration;
  final bool success;
  final McpFailureReason? errorReason;
  final DateTime timestamp;
  final Map<String, dynamic>? metadata;

  McpToolEvent({
    required this.toolName,
    required this.duration,
    required this.success,
    this.errorReason,
    this.metadata,
  }) : timestamp = DateTime.now();

  Map<String, dynamic> toJson() => {
        'tool': toolName,
        'duration_ms': duration.inMilliseconds,
        'success': success,
        if (errorReason != null) 'error_reason': errorReason!.name,
        'timestamp': timestamp.toIso8601String(),
        if (metadata != null) 'metadata': metadata,
      };
}

/// Analytics service for MCP operations
class McpAnalytics {
  static final McpAnalytics _instance = McpAnalytics._internal();
  factory McpAnalytics() => _instance;
  McpAnalytics._internal();

  final List<McpToolEvent> _events = [];
  final _eventController = StreamController<McpToolEvent>.broadcast();

  /// Stream of tool execution events
  Stream<McpToolEvent> get events => _eventController.stream;

  /// Recent events (last 100)
  List<McpToolEvent> get recentEvents => List.unmodifiable(
        _events.length > 100 ? _events.sublist(_events.length - 100) : _events,
      );

  /// Record a tool execution event
  void recordToolExecution({
    required String toolName,
    required Duration duration,
    required bool success,
    McpFailureReason? errorReason,
    Map<String, dynamic>? metadata,
  }) {
    final event = McpToolEvent(
      toolName: toolName,
      duration: duration,
      success: success,
      errorReason: errorReason,
      metadata: metadata,
    );

    _events.add(event);
    _eventController.add(event);

    // Log in debug mode
    if (kDebugMode) {
      final status = success ? '✓' : '✗';
      final errorInfo = errorReason != null ? ' (${errorReason.name})' : '';
      debugPrint(
        '[$status MCP] $toolName: ${duration.inMilliseconds}ms$errorInfo',
      );
    }

    // Keep only last 1000 events in memory
    if (_events.length > 1000) {
      _events.removeRange(0, _events.length - 1000);
    }
  }

  /// Get analytics summary
  Map<String, dynamic> getSummary() {
    if (_events.isEmpty) {
      return {
        'total_calls': 0,
        'tools': {},
      };
    }

    final toolStats = <String, Map<String, dynamic>>{};

    for (final event in _events) {
      final stats = toolStats.putIfAbsent(
          event.toolName,
          () => {
                'calls': 0,
                'successes': 0,
                'failures': 0,
                'total_duration_ms': 0,
              });

      stats['calls'] = (stats['calls'] as int) + 1;
      if (event.success) {
        stats['successes'] = (stats['successes'] as int) + 1;
      } else {
        stats['failures'] = (stats['failures'] as int) + 1;
      }
      stats['total_duration_ms'] =
          (stats['total_duration_ms'] as int) + event.duration.inMilliseconds;
    }

    // Calculate averages
    for (final entry in toolStats.entries) {
      final stats = entry.value;
      final calls = stats['calls'] as int;
      stats['avg_duration_ms'] = (stats['total_duration_ms'] as int) / calls;
      stats['success_rate'] = (stats['successes'] as int) / calls;
    }

    return {
      'total_calls': _events.length,
      'total_successes': _events.where((e) => e.success).length,
      'total_failures': _events.where((e) => !e.success).length,
      'tools': toolStats,
      'period_start': _events.first.timestamp.toIso8601String(),
      'period_end': _events.last.timestamp.toIso8601String(),
    };
  }

  /// Clear all events
  void clear() {
    _events.clear();
  }

  /// Dispose resources
  void dispose() {
    _eventController.close();
  }
}

/// Wrapper function to track tool execution with analytics
Future<Map<String, dynamic>> trackToolExecution<T>({
  required String toolName,
  required Future<Map<String, dynamic>> Function() execution,
  Map<String, dynamic>? metadata,
}) async {
  final stopwatch = Stopwatch()..start();
  McpFailureReason? errorReason;

  try {
    final result = await execution();
    stopwatch.stop();

    // Check if result indicates an error
    final isError = result['isError'] == true || result['error'] == true;

    McpAnalytics().recordToolExecution(
      toolName: toolName,
      duration: stopwatch.elapsed,
      success: !isError,
      errorReason: isError ? McpFailureReason.internalError : null,
      metadata: metadata,
    );

    return result;
  } catch (e) {
    stopwatch.stop();

    // Determine error reason from exception
    if (e.toString().contains('not found')) {
      errorReason = McpFailureReason.screenshotNotFound;
    } else if (e.toString().contains('timeout')) {
      errorReason = McpFailureReason.timeout;
    } else {
      errorReason = McpFailureReason.internalError;
    }

    McpAnalytics().recordToolExecution(
      toolName: toolName,
      duration: stopwatch.elapsed,
      success: false,
      errorReason: errorReason,
      metadata: {...?metadata, 'error': e.toString()},
    );

    return McpError(
      reason: errorReason,
      details: e.toString(),
    ).toToolResult();
  }
}

/// MCP Tools Configuration
enum McpToolsConfiguration {
  /// All tools enabled
  all,

  /// Only core tools (list, get metadata, get specs)
  core,

  /// Minimal tools (list only)
  minimal,
}

extension McpToolsConfigurationExt on McpToolsConfiguration {
  bool includes(String toolName) {
    switch (this) {
      case McpToolsConfiguration.all:
        return true;
      case McpToolsConfiguration.core:
        return [
          'list_screenshots',
          'get_screenshot_metadata',
          'get_design_specifications',
        ].contains(toolName);
      case McpToolsConfiguration.minimal:
        return toolName == 'list_screenshots';
    }
  }

  List<String> get enabledTools {
    switch (this) {
      case McpToolsConfiguration.all:
        return [
          'list_screenshots',
          'get_screenshot_metadata',
          'get_design_specifications',
          'analyze_screenshot_ai',
          'generate_design_suggestions',
          'search_similar_designs',
        ];
      case McpToolsConfiguration.core:
        return [
          'list_screenshots',
          'get_screenshot_metadata',
          'get_design_specifications',
        ];
      case McpToolsConfiguration.minimal:
        return ['list_screenshots'];
    }
  }
}
