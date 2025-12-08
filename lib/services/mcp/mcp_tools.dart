/// MCP Tool Definitions
///
/// Centralized tool definitions following official MCP schema patterns.
/// Each tool includes name, description, input schema, and annotations.
library;

import 'dart:convert';

/// All available MCP tools for the ADH server
class McpTools {
  /// List screenshots with optional filtering and pagination
  static const Map<String, dynamic> listScreenshots = {
    'name': 'list_screenshots',
    'description':
        'List screenshots from the design inspiration library with optional filtering and pagination',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'limit': {
          'type': 'integer',
          'description': 'Maximum number of results to return (default: 20)',
          'default': 20,
        },
        'offset': {
          'type': 'integer',
          'description': 'Number of results to skip for pagination',
          'default': 0,
        },
        'title_query': {
          'type': 'string',
          'description': 'Search query to filter screenshots by title',
        },
        'tag': {
          'type': 'string',
          'description': 'Filter screenshots by a specific tag',
        },
        'favorites_only': {
          'type': 'boolean',
          'description': 'Only return favorited screenshots',
          'default': false,
        },
      },
      'additionalProperties': false,
    },
    'annotations': {
      'title': 'List Screenshots',
      'readOnlyHint': true,
    },
  };

  /// Get metadata for a specific screenshot
  static const Map<String, dynamic> getScreenshotMetadata = {
    'name': 'get_screenshot_metadata',
    'description': 'Get detailed metadata for a specific screenshot by its ID',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'screenshot_id': {
          'type': 'string',
          'description': 'UUID of the screenshot to retrieve',
        },
      },
      'required': ['screenshot_id'],
      'additionalProperties': false,
    },
    'annotations': {
      'title': 'Get Screenshot Metadata',
      'readOnlyHint': true,
    },
  };

  /// Get AI-generated design specifications
  static const Map<String, dynamic> getDesignSpecifications = {
    'name': 'get_design_specifications',
    'description':
        'Get AI-generated design specifications for a screenshot including colors, typography, and layout',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'screenshot_id': {
          'type': 'string',
          'description': 'UUID of the screenshot',
        },
      },
      'required': ['screenshot_id'],
      'additionalProperties': false,
    },
    'annotations': {
      'title': 'Get Design Specifications',
      'readOnlyHint': true,
    },
  };

  /// AI-powered screenshot analysis
  static const Map<String, dynamic> analyzeScreenshotAi = {
    'name': 'analyze_screenshot_ai',
    'description':
        'Perform AI-powered analysis of a screenshot for design patterns, colors, typography, and layout',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'screenshot_id': {
          'type': 'string',
          'description': 'UUID of the screenshot to analyze',
        },
        'analysis_type': {
          'type': 'string',
          'enum': ['full', 'colors', 'typography', 'layout', 'components'],
          'description': 'Type of analysis to perform (default: full)',
          'default': 'full',
        },
        'include_suggestions': {
          'type': 'boolean',
          'description':
              'Include design improvement suggestions in the analysis',
          'default': false,
        },
      },
      'required': ['screenshot_id'],
      'additionalProperties': false,
    },
    'annotations': {
      'title': 'AI Screenshot Analysis',
      'readOnlyHint': true,
    },
  };

  /// Generate AI design suggestions
  static const Map<String, dynamic> generateDesignSuggestions = {
    'name': 'generate_design_suggestions',
    'description':
        'Generate AI-powered design improvement suggestions based on a screenshot',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'screenshot_id': {
          'type': 'string',
          'description': 'UUID of the screenshot',
        },
        'focus_area': {
          'type': 'string',
          'enum': ['accessibility', 'aesthetics', 'usability', 'performance'],
          'description': 'Area to focus suggestions on',
        },
        'max_suggestions': {
          'type': 'integer',
          'description': 'Maximum number of suggestions to return',
          'default': 5,
        },
      },
      'required': ['screenshot_id'],
      'additionalProperties': false,
    },
    'annotations': {
      'title': 'Generate Design Suggestions',
      'readOnlyHint': true,
    },
  };

  /// Search for similar designs
  static const Map<String, dynamic> searchSimilarDesigns = {
    'name': 'search_similar_designs',
    'description':
        'Find screenshots with similar design patterns, colors, or style',
    'inputSchema': {
      'type': 'object',
      'properties': {
        'screenshot_id': {
          'type': 'string',
          'description': 'UUID of the reference screenshot',
        },
        'similarity_type': {
          'type': 'string',
          'enum': ['visual', 'colors', 'layout', 'style'],
          'description': 'Type of similarity to search for',
          'default': 'visual',
        },
        'limit': {
          'type': 'integer',
          'description': 'Maximum number of similar screenshots to return',
          'default': 10,
        },
      },
      'required': ['screenshot_id'],
      'additionalProperties': false,
    },
    'annotations': {
      'title': 'Search Similar Designs',
      'readOnlyHint': true,
    },
  };

  /// Get all available tools
  static List<Map<String, dynamic>> get allTools => [
        listScreenshots,
        getScreenshotMetadata,
        getDesignSpecifications,
        analyzeScreenshotAi,
        generateDesignSuggestions,
        searchSimilarDesigns,
      ];

  /// Get tool by name
  static Map<String, dynamic>? getToolByName(String name) {
    return allTools.firstWhere(
      (tool) => tool['name'] == name,
      orElse: () => {},
    );
  }

  /// Encode tools list for MCP response
  static String encodeToolsList() {
    return jsonEncode({'tools': allTools});
  }
}
