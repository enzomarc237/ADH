import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screenshot.dart';
import '../providers/screenshot_provider.dart';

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
// CORE DATA PROVIDERS - Wire to existing ScreenshotProvider
// ============================================================================

/// Access the old ScreenshotProvider (from Provider package) via context
/// This provider should be populated from the existing ChangeNotifier
final screenshotProviderRefProvider = Provider<ScreenshotProvider?>((ref) {
  // This will be set by calling code - returning null as placeholder
  // In a real migration, you'd access this via context.watch<ScreenshotProvider>()
  return null;
});

/// Fetch all screenshots from the database
final screenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  // For now, return empty list as placeholder
  // Will be replaced by actual repository call via context binding
  return [];
});

// ============================================================================
// COMPOSED FILTERED RESULTS PROVIDER
// ============================================================================

/// Main filtered screenshots provider that composes all filters
/// Watches all filter state and returns filtered results
final filteredScreenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final selectedTags = ref.watch(selectedTagsProvider);
  final categoryId = ref.watch(selectedCategoryIdProvider);
  final favoritesOnly = ref.watch(showFavoritesOnlyProvider);

  // Get the provider instance (will be passed in from the widget layer)
  // For now, return a filtered version based on state
  // This is a placeholder until the old ScreenshotProvider is properly integrated
  return [];
});

// ============================================================================
// UI STATE PROVIDERS
// ============================================================================

/// Selected screenshots for multi-select operations
final selectedScreenshotsProvider = StateProvider<Set<String>>((ref) => {});

/// Number of grid columns (responsive)
final gridColumnsProvider = StateProvider<int>((ref) => 3);
