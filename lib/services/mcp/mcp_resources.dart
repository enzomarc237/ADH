/// MCP Resources Provider
///
/// Provides resource discovery and content reading capabilities
/// following the MCP resources specification.
library;

import 'dart:convert';
import '../../repositories/screenshot_repository.dart';

/// Resource definitions and handlers for MCP resources
class McpResources {
  final ScreenshotRepository _repository;

  McpResources(this._repository);

  /// List all available resources
  Future<Map<String, dynamic>> listResources() async {
    return {
      'resources': [
        {
          'uri': 'adh://screenshots/library',
          'name': 'Screenshot Library',
          'description':
              'Access to the full collection of stored design screenshots',
          'mimeType': 'application/json',
        },
        {
          'uri': 'adh://screenshots/favorites',
          'name': 'Favorite Screenshots',
          'description': 'Collection of favorited design screenshots',
          'mimeType': 'application/json',
        },
        {
          'uri': 'adh://specs/all',
          'name': 'All Design Specifications',
          'description':
              'AI-generated design specifications for all screenshots',
          'mimeType': 'application/json',
        },
        {
          'uri': 'adh://tags/index',
          'name': 'Tag Index',
          'description': 'All available tags with usage counts',
          'mimeType': 'application/json',
        },
        {
          'uri': 'adh://stats/overview',
          'name': 'Library Statistics',
          'description': 'Overview statistics of the screenshot library',
          'mimeType': 'application/json',
        },
      ],
    };
  }

  /// Read a specific resource by URI
  Future<Map<String, dynamic>> readResource(String uri) async {
    final parsedUri = Uri.parse(uri);

    if (parsedUri.scheme != 'adh') {
      return _errorResponse('Unsupported URI scheme: ${parsedUri.scheme}');
    }

    switch (parsedUri.path) {
      case '/screenshots/library':
        return await _readScreenshotsLibrary();
      case '/screenshots/favorites':
        return await _readFavoriteScreenshots();
      case '/specs/all':
        return await _readAllSpecs();
      case '/tags/index':
        return await _readTagIndex();
      case '/stats/overview':
        return await _readStatsOverview();
      default:
        // Check if it's a specific screenshot resource
        if (parsedUri.path.startsWith('/screenshots/')) {
          final id = parsedUri.path.replaceFirst('/screenshots/', '');
          return await _readScreenshotById(id);
        }
        return _errorResponse('Unknown resource: $uri');
    }
  }

  Future<Map<String, dynamic>> _readScreenshotsLibrary() async {
    final screenshots = await _repository.getAllScreenshots(limit: 100);
    return {
      'contents': [
        {
          'uri': 'adh://screenshots/library',
          'mimeType': 'application/json',
          'text': jsonEncode({
            'count': screenshots.length,
            'screenshots': screenshots.map((s) => s.toJson()).toList(),
          }),
        }
      ],
    };
  }

  Future<Map<String, dynamic>> _readFavoriteScreenshots() async {
    final allScreenshots = await _repository.getAllScreenshots(limit: 100);
    // Filter favorites in code since repository doesn't support favoritesOnly
    final screenshots = allScreenshots.where((s) => s.isFavorite).toList();
    return {
      'contents': [
        {
          'uri': 'adh://screenshots/favorites',
          'mimeType': 'application/json',
          'text': jsonEncode({
            'count': screenshots.length,
            'screenshots': screenshots.map((s) => s.toJson()).toList(),
          }),
        }
      ],
    };
  }

  Future<Map<String, dynamic>> _readScreenshotById(String id) async {
    final screenshot = await _repository.getScreenshotById(id);
    if (screenshot == null) {
      return _errorResponse('Screenshot not found: $id');
    }
    return {
      'contents': [
        {
          'uri': 'adh://screenshots/$id',
          'mimeType': 'application/json',
          'text': jsonEncode(screenshot.toJson()),
        }
      ],
    };
  }

  Future<Map<String, dynamic>> _readAllSpecs() async {
    // Get all screenshots and their specs
    final screenshots = await _repository.getAllScreenshots(limit: 100);
    final specsData = <Map<String, dynamic>>[];

    for (final screenshot in screenshots) {
      final specs = await _repository.getDesignSpecification(screenshot.id);
      if (specs != null) {
        specsData.add({
          'screenshot_id': screenshot.id,
          'title': screenshot.title,
          'specifications': specs.toJson(),
        });
      }
    }

    return {
      'contents': [
        {
          'uri': 'adh://specs/all',
          'mimeType': 'application/json',
          'text': jsonEncode({
            'count': specsData.length,
            'specifications': specsData,
          }),
        }
      ],
    };
  }

  Future<Map<String, dynamic>> _readTagIndex() async {
    final screenshots = await _repository.getAllScreenshots(limit: 1000);
    final tagCounts = <String, int>{};

    for (final screenshot in screenshots) {
      for (final tag in screenshot.tags) {
        tagCounts[tag] = (tagCounts[tag] ?? 0) + 1;
      }
    }

    // Sort by count descending
    final sortedTags = tagCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return {
      'contents': [
        {
          'uri': 'adh://tags/index',
          'mimeType': 'application/json',
          'text': jsonEncode({
            'total_tags': sortedTags.length,
            'tags': sortedTags
                .map((e) => {'name': e.key, 'count': e.value})
                .toList(),
          }),
        }
      ],
    };
  }

  Future<Map<String, dynamic>> _readStatsOverview() async {
    final allScreenshots = await _repository.getAllScreenshots(limit: 10000);
    final favorites = allScreenshots.where((s) => s.isFavorite).length;
    final withSpecs = <int>[];

    // Count screenshots with specs
    for (final screenshot in allScreenshots) {
      final specs = await _repository.getDesignSpecification(screenshot.id);
      if (specs != null) {
        withSpecs.add(1);
      }
    }

    // Collect all tags
    final allTags = <String>{};
    for (final screenshot in allScreenshots) {
      allTags.addAll(screenshot.tags);
    }

    return {
      'contents': [
        {
          'uri': 'adh://stats/overview',
          'mimeType': 'application/json',
          'text': jsonEncode({
            'total_screenshots': allScreenshots.length,
            'favorites_count': favorites,
            'with_specifications': withSpecs.length,
            'unique_tags': allTags.length,
            'last_updated': DateTime.now().toIso8601String(),
          }),
        }
      ],
    };
  }

  Map<String, dynamic> _errorResponse(String message) {
    return {
      'contents': [
        {
          'uri': 'error',
          'mimeType': 'text/plain',
          'text': message,
        }
      ],
    };
  }
}
