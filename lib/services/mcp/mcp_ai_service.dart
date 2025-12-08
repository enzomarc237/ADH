/// MCP AI Service
///
/// AI integration for MCP tools using the existing LLM service.
/// Provides AI-powered analysis, suggestions, and similarity search.
library;

import 'dart:io';
import '../../models/screenshot.dart';
import '../../repositories/screenshot_repository.dart';
import '../llm_service.dart';

/// AI-powered service for MCP tool handlers
class McpAiService {
  final LlmService _llmService;
  final ScreenshotRepository _repository;

  McpAiService(this._llmService, this._repository);

  /// Analyze a screenshot using AI
  Future<Map<String, dynamic>> analyzeScreenshot({
    required String screenshotId,
    required String analysisType,
    bool includeSuggestions = false,
  }) async {
    final screenshot = await _repository.getScreenshotById(screenshotId);
    if (screenshot == null) {
      return {
        'error': true,
        'message': 'Screenshot not found',
      };
    }

    // Check if file exists
    final imageFile = File(screenshot.imagePath);
    if (!imageFile.existsSync()) {
      return {
        'error': true,
        'message': 'Screenshot image file not found',
      };
    }

    try {
      Map<String, dynamic> analysis = {};

      switch (analysisType) {
        case 'colors':
          // Use design insights which includes color info
          analysis = await _llmService
              .analyzeImageForDesignInsights(screenshot.imagePath);
          break;
        case 'typography':
          analysis =
              await _llmService.analyzeImageForTypography(screenshot.imagePath);
          break;
        case 'layout':
          analysis = await _llmService
              .analyzeImageForDesignInsights(screenshot.imagePath);
          break;
        case 'components':
          final components =
              await _llmService.analyzeImageForComponents(screenshot.imagePath);
          analysis = {'components': components};
          break;
        default: // 'full'
          // Run multiple analyses for full analysis
          final designInsights = await _llmService
              .analyzeImageForDesignInsights(screenshot.imagePath);
          final typography =
              await _llmService.analyzeImageForTypography(screenshot.imagePath);
          final components =
              await _llmService.analyzeImageForComponents(screenshot.imagePath);

          analysis = {
            'design': designInsights,
            'typography': typography,
            'components': components,
          };
      }

      return {
        'screenshot_id': screenshotId,
        'analysis_type': analysisType,
        'analysis': analysis,
      };
    } catch (e) {
      return {
        'error': true,
        'message': 'AI analysis failed: $e',
      };
    }
  }

  /// Generate design improvement suggestions
  Future<Map<String, dynamic>> generateSuggestions({
    required String screenshotId,
    String? focusArea,
    int maxSuggestions = 5,
  }) async {
    final screenshot = await _repository.getScreenshotById(screenshotId);
    if (screenshot == null) {
      return {
        'error': true,
        'message': 'Screenshot not found',
      };
    }

    // Check if file exists
    final imageFile = File(screenshot.imagePath);
    if (!imageFile.existsSync()) {
      return {
        'error': true,
        'message': 'Screenshot image file not found',
      };
    }

    try {
      // Use the design insights analysis which includes recommendations
      final designInsights =
          await _llmService.analyzeImageForDesignInsights(screenshot.imagePath);

      // Extract suggestions from various fields
      final suggestions = <Map<String, dynamic>>[];
      int id = 1;

      // Extract from insights field
      if (designInsights['insights'] != null) {
        final insightsText = designInsights['insights'].toString();
        suggestions.add({
          'id': id++,
          'title': 'Design Insights',
          'description': insightsText,
          'priority': 'medium',
          'category': 'general',
        });
      }

      // Extract accessibility info
      if (designInsights['accessibility_analysis'] != null) {
        final accessibilityText =
            designInsights['accessibility_analysis'].toString();
        suggestions.add({
          'id': id++,
          'title': 'Accessibility Considerations',
          'description': accessibilityText,
          'priority': 'high',
          'category': 'accessibility',
        });
      }

      // Filter by focus area if provided
      List<Map<String, dynamic>> filteredSuggestions;
      if (focusArea != null) {
        filteredSuggestions = suggestions
            .where(
                (s) => s['category'] == focusArea || s['category'] == 'general')
            .take(maxSuggestions)
            .toList();
      } else {
        filteredSuggestions = suggestions.take(maxSuggestions).toList();
      }

      return {
        'screenshot_id': screenshotId,
        'focus_area': focusArea,
        'suggestions': filteredSuggestions,
        'total_count': filteredSuggestions.length,
      };
    } catch (e) {
      return {
        'error': true,
        'message': 'Failed to generate suggestions: $e',
      };
    }
  }

  /// Search for similar designs (tag-based similarity)
  Future<Map<String, dynamic>> searchSimilarDesigns({
    required String screenshotId,
    required String similarityType,
    int limit = 10,
  }) async {
    final referenceScreenshot =
        await _repository.getScreenshotById(screenshotId);
    if (referenceScreenshot == null) {
      return {
        'error': true,
        'message': 'Reference screenshot not found',
      };
    }

    // Get all screenshots for comparison
    final allScreenshots = await _repository.getAllScreenshots(limit: 100);

    // Filter out the reference screenshot
    final candidates =
        allScreenshots.where((s) => s.id != screenshotId).toList();

    if (candidates.isEmpty) {
      return {
        'screenshot_id': screenshotId,
        'similarity_type': similarityType,
        'similar_screenshots': [],
        'total_found': 0,
      };
    }

    // Calculate similarity scores based on tags
    final scoredScreenshots = _calculateSimilarityScores(
      reference: referenceScreenshot,
      candidates: candidates,
      similarityType: similarityType,
    );

    // Sort by score and take top results
    scoredScreenshots
        .sort((a, b) => (b['score'] as num).compareTo(a['score'] as num));
    final topResults = scoredScreenshots.take(limit).toList();

    return {
      'screenshot_id': screenshotId,
      'similarity_type': similarityType,
      'similar_screenshots': topResults,
      'total_found': topResults.length,
    };
  }

  List<Map<String, dynamic>> _calculateSimilarityScores({
    required Screenshot reference,
    required List<Screenshot> candidates,
    required String similarityType,
  }) {
    final results = <Map<String, dynamic>>[];

    for (final candidate in candidates) {
      double score = 0.0;

      switch (similarityType) {
        case 'colors':
          // Compare based on color-related tags
          final colorTags = [
            'dark',
            'light',
            'colorful',
            'minimal',
            'vibrant',
            'dark mode',
            'light mode'
          ];
          final refColorTags = reference.tags
              .where((t) => colorTags.any((ct) => t.toLowerCase().contains(ct)))
              .toSet();
          final candColorTags = candidate.tags
              .where((t) => colorTags.any((ct) => t.toLowerCase().contains(ct)))
              .toSet();
          final intersection = refColorTags.intersection(candColorTags);
          score = refColorTags.isEmpty
              ? 0
              : intersection.length / refColorTags.length;
          break;

        case 'layout':
          // Compare based on layout-related tags
          final layoutTags = [
            'grid',
            'cards',
            'list',
            'dashboard',
            'form',
            'navigation'
          ];
          final refLayoutTags = reference.tags
              .where(
                  (t) => layoutTags.any((lt) => t.toLowerCase().contains(lt)))
              .toSet();
          final candLayoutTags = candidate.tags
              .where(
                  (t) => layoutTags.any((lt) => t.toLowerCase().contains(lt)))
              .toSet();
          final intersection = refLayoutTags.intersection(candLayoutTags);
          score = refLayoutTags.isEmpty
              ? 0
              : intersection.length / refLayoutTags.length;
          break;

        case 'style':
          // Compare based on style-related tags
          final styleTags = [
            'modern',
            'classic',
            'minimal',
            'flat',
            'gradient',
            'material',
            'ios'
          ];
          final refStyleTags = reference.tags
              .where((t) => styleTags.any((st) => t.toLowerCase().contains(st)))
              .toSet();
          final candStyleTags = candidate.tags
              .where((t) => styleTags.any((st) => t.toLowerCase().contains(st)))
              .toSet();
          final intersection = refStyleTags.intersection(candStyleTags);
          score = refStyleTags.isEmpty
              ? 0
              : intersection.length / refStyleTags.length;
          break;

        default: // 'visual' - general tag overlap (Jaccard similarity)
          final refTags = reference.tags.map((t) => t.toLowerCase()).toSet();
          final candTags = candidate.tags.map((t) => t.toLowerCase()).toSet();
          final intersection = refTags.intersection(candTags);
          final union = refTags.union(candTags);
          score = union.isEmpty ? 0 : intersection.length / union.length;
      }

      if (score > 0) {
        results.add({
          'screenshot_id': candidate.id,
          'title': candidate.title,
          'score': score,
          'matching_tags': reference.tags
              .where((t) => candidate.tags
                  .any((ct) => ct.toLowerCase() == t.toLowerCase()))
              .toList(),
        });
      }
    }

    return results;
  }
}
