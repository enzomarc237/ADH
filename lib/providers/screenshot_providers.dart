import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screenshot.dart';

// Core data providers
final screenshotRepositoryProvider = Provider((ref) {
  // This accesses the existing ScreenshotProvider from the Provider package
  // as a bridge to the repository layer
  throw UnsupportedError('Use old provider pattern for now');
});

/// Fetch all screenshots from the database
final screenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  // TODO: Replace with actual repository call once fully migrated
  return [];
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
// COMPOSED FILTERED RESULTS PROVIDER
// ============================================================================

/// Main filtered screenshots provider that composes all filters
final filteredScreenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  ref.watch(searchQueryProvider);
  ref.watch(selectedTagsProvider);
  ref.watch(selectedCategoryIdProvider);
  ref.watch(showFavoritesOnlyProvider);

  // TODO: Call repository with composed filters
  // For now, return empty list until fully migrated
  return [];
});

// ============================================================================
// UI STATE PROVIDERS
// ============================================================================

/// Selected screenshots for multi-select operations
final selectedScreenshotsProvider = StateProvider<Set<String>>((ref) => {});

/// Number of grid columns (responsive)
final gridColumnsProvider = StateProvider<int>((ref) => 3);
