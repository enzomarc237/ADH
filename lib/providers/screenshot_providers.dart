import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screenshot.dart';
import '../repositories/screenshot_repository.dart';
import '../services/database_service.dart';
import '../services/file_storage_service.dart';
import '../services/image_analysis_service.dart';
import '../services/llm_service.dart';
import 'settings_notifier_provider.dart'; // Import for SettingsNotifier

// ============================================================================
// CORE INFRASTRUCTURE PROVIDERS
// ============================================================================

/// Database service provider
final databaseServiceProvider = Provider<DatabaseService>((ref) {
  return DatabaseService();
});

/// Screenshot repository provider
final screenshotRepositoryProvider = Provider<ScreenshotRepository>((ref) {
  final dbService = ref.watch(databaseServiceProvider);
  return ScreenshotRepository(dbService);
});

/// File storage service provider
final fileStorageServiceProvider = Provider<FileStorageService>((ref) {
  return FileStorageService();
});

/// LLM Service provider
final llmServiceProvider = Provider<LlmService>((ref) {
  final settingsNotifier = ref.watch(settingsNotifierProvider.notifier);
  return LlmService(settingsNotifier);
});

/// Image Analysis Service provider
final imageAnalysisServiceProvider = Provider<ImageAnalysisService>((ref) {
  final llmService = ref.watch(llmServiceProvider);
  return ImageAnalysisService(llmService);
});

// ============================================================================
// FILTER STATE PROVIDERS
// ============================================================================

/// Search query state
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Selected tags for filtering
final selectedTagsProvider = StateProvider<List<String>>((ref) => []);

/// Selected category ID for filtering
final selectedCategoryIdProvider = StateProvider<String?>((ref) => null);

/// Show favorites only toggle
final showFavoritesOnlyProvider = StateProvider<bool>((ref) => false);

// ============================================================================
// CORE DATA PROVIDERS
// ============================================================================

/// Fetch all screenshots from the database
final screenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  final repository = ref.watch(screenshotRepositoryProvider);
  return await repository.getAllScreenshots();
});

/// Fetch all unique tags from the database
final allTagsProvider = FutureProvider<List<String>>((ref) async {
  final repository = ref.watch(screenshotRepositoryProvider);
  final tags = await repository.getAllTags();
  debugPrint('allTagsProvider fetched ${tags.length} tags');
  return tags;
});

/// Fetch all unique categories from the database
final allCategoriesProvider = FutureProvider<List<String>>((ref) async {
  final repository = ref.watch(screenshotRepositoryProvider);
  final categories = await repository.getAllCategories();
  debugPrint('allCategoriesProvider fetched ${categories.length} categories');
  return categories;
});

// ============================================================================
// COMPOSED FILTERED RESULTS PROVIDER
// ============================================================================

/// Main filtered screenshots provider that composes all filters
/// Watches all filter state and returns filtered results
final filteredScreenshotsProvider =
    FutureProvider<List<Screenshot>>((ref) async {
  final repository = ref.watch(screenshotRepositoryProvider);

  final query = ref.watch(searchQueryProvider);
  final tags = ref.watch(selectedTagsProvider);
  final categoryId = ref.watch(selectedCategoryIdProvider);
  final showFavoritesOnly = ref.watch(showFavoritesOnlyProvider);

  return await repository.getAllScreenshots(
    titleQuery: query.isEmpty ? null : query,
    tags: tags.isEmpty ? null : tags,
    categories: categoryId == null ? null : [categoryId],
    isFavorite: showFavoritesOnly ? true : null,
  );
});

// ============================================================================
// UI STATE PROVIDERS
// ============================================================================

/// Selected screenshots for multi-select operations
final selectedScreenshotsProvider = StateProvider<Set<String>>((ref) => {});

/// Number of grid columns (responsive)
final gridColumnsProvider = StateProvider<int>((ref) => 3);

// ============================================================================
// SCREENSHOT ACTION NOTIFIER
// ============================================================================
// Note: ScreenshotActionNotifier is defined in screenshot_action_notifier.dart
// This is imported to avoid circular dependencies
