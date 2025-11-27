# Grid Modernization - Integration Guide

**Status**: Architecture complete, ready for provider wiring  
**Date**: November 27, 2025

---

## Overview

The grid modernization has been fully implemented and integrated into `HomeScreen`. All components are in place, but they still need to be wired to actual data operations. This guide covers the remaining integration steps.

---

## Current State

✅ **Completed**
- All 12 new widgets created and integrated
- ProviderScope wrapping HomeScreen
- Components layered: SearchBar → TagFilterBar → KeyboardHandler → DropTarget → Grid
- UI fully functional (visual feedback, interactions, state management structure)
- ✅ Wire providers to actual database operations (Nov 27, 2025)
- ✅ Filter composition in SearchQuery + SelectedTags + ShowFavoritesOnly
- ✅ File imports in drop target with batch upload and error handling
- ✅ Multi-select batch operations (delete, favorite)
- ✅ Error/loading states from ScreenshotProvider
- ✅ Keyboard shortcuts (Cmd+V, Delete, Cmd+A)

⚠️ **Pending**
- Favorite filtering in sidebar navigation
- Advanced search with category filtering
- Undo/redo for batch operations
- Performance optimization for 500+ screenshots

---

## Architecture

### Riverpod Providers (in `lib/providers/screenshot_providers.dart`)

```dart
// ✅ Already created, needs wiring:
final screenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  return await ref.watch(screenshotRepositoryProvider).getAllScreenshots();
  // TODO: Replace with actual repository call
});

final searchQueryProvider = StateProvider<String>((ref) => '');
final selectedTagsProvider = StateProvider<List<String>>((ref) => []);
final selectedCategoryIdProvider = StateProvider<String?>((ref) => null);
final showFavoritesOnlyProvider = StateProvider<bool>((ref) => false);
final selectedScreenshotsProvider = StateProvider<Set<String>>((ref) => {});

final filteredScreenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  // Watches all filters
  ref.watch(searchQueryProvider);
  ref.watch(selectedTagsProvider);
  ref.watch(selectedCategoryIdProvider);
  ref.watch(showFavoritesOnlyProvider);
  
  // TODO: Call repository with composed filters
  return [];
});
```

### Widget Integration (in `lib/screens/home_screen.dart`)

```
HomeScreen (StatefulWidget)
  └─ ProviderScope
     └─ MacosScaffold
        └─ ContentArea
           ├─ ScreenshotSearchBar
           ├─ TagFilterBar
           └─ Expanded
              └─ GridKeyboardHandler
                 └─ ScreenshotGridDropTarget
                    └─ ScreenshotGrid
                       └─ ScreenshotGridItem × N
```

---

## Integration Steps

### Step 1: Connect Filters to ScreenshotProvider

**File**: `lib/screens/home_screen.dart` → `_buildScreenshotsView()`

Replace TODO comments with actual provider calls:

```dart
ScreenshotSearchBar(
  onSearchChanged: () {
    // Wire to ref.read(searchQueryProvider.notifier).state
    // This should be done via ConsumerWidget wrapper
  },
),

TagFilterBar(
  onFilterChanged: () {
    // Called when user clicks a filter chip
    // Already wired inside TagFilterBar to update providers
  },
),
```

**Status**: ScreenshotSearchBar & TagFilterBar already wire to Riverpod internally. HomeScreen just needs to read filtered results.

### Step 2: Create ConsumerWidget Wrapper

Convert `_buildScreenshotsView` to a ConsumerWidget to access Riverpod providers:

```dart
class ScreenshotsViewWidget extends ConsumerWidget {
  final ScreenshotProvider provider;
  
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Can now read Riverpod providers:
    // final filtered = ref.watch(filteredScreenshotsProvider);
    
    return ScreenshotGrid(
      screenshots: filtered,
      // ... rest of build
    );
  }
}
```

### Step 3: Implement File Drop Handler

**File**: `lib/widgets/screenshot_grid_drop_target.dart` → `_handleFileDrop()`

Wire file imports:

```dart
void _handleFileDrop(List<dynamic> files) {
  final imagePaths = files
      .where((f) => f != null && _isImageFile(f.toString()))
      .map((f) => f.toString())
      .toList();

  // Call parent's onFilesDropped callback
  widget.onFilesDropped(imagePaths);
  
  // TODO: In HomeScreen._buildScreenshotsView:
  // onFilesDropped: (paths) async {
  //   // Import each file via provider.uploadScreenshot()
  // }
}
```

### Step 4: Implement Batch Operations

**File**: `lib/widgets/selection_toolbar.dart`

The SelectionToolbar is created but not yet integrated into the grid. To add it:

1. Wrap grid with a Consumer to watch `selectedScreenshotsProvider`
2. Show toolbar when `selectedScreenshots.isNotEmpty`
3. Wire batch action buttons:

```dart
// In _buildScreenshotsView, above the grid:
Consumer(
  builder: (context, ref, child) {
    final selected = ref.watch(selectedScreenshotsProvider);
    
    return Column(
      children: [
        if (selected.isNotEmpty)
          SelectionToolbar(
            onDeleteSelected: () {
              // Delete selected screenshots
              for (final id in selected) {
                provider.deleteScreenshot(id);
              }
              ref.read(selectedScreenshotsProvider.notifier).state = {};
            },
            onFavoriteSelected: () {
              // Favorite selected screenshots
              // TODO: Implement in provider
            },
            onClearSelection: () {
              ref.read(selectedScreenshotsProvider.notifier).state = {};
            },
          ),
        Expanded(child: child!),
      ],
    );
  },
  child: GridKeyboardHandler(/* ... */),
),
```

### Step 5: Handle Keyboard Shortcuts

**File**: `lib/widgets/grid_keyboard_handler.dart` → callbacks

Already implemented, just needs wiring in HomeScreen:

```dart
GridKeyboardHandler(
  onPasteDetected: () {
    _showUploadDialog(context);  // ✅ Already done
  },
  onDeletePressed: () {
    // Delete selected items
    // Get selected from ref.watch(selectedScreenshotsProvider)
    // Call provider.deleteScreenshot() for each
  },
  onSelectAll: () {
    // Select all visible screenshots
    // ref.read(selectedScreenshotsProvider.notifier).state = 
    //   provider.screenshots.map((s) => s.id).toSet();
  },
  child: /* ... */,
),
```

### Step 6: Wire Repository to Providers

**File**: `lib/providers/screenshot_providers.dart`

Create a repository provider and wire filtered results:

```dart
final screenshotRepositoryProvider = Provider((ref) {
  // Return the existing ScreenshotProvider as a repository wrapper
  // or create a new Repository class
});

final filteredScreenshotsProvider = FutureProvider<List<Screenshot>>((ref) async {
  final query = ref.watch(searchQueryProvider);
  final tags = ref.watch(selectedTagsProvider);
  final categoryId = ref.watch(selectedCategoryIdProvider);
  final favoritesOnly = ref.watch(showFavoritesOnlyProvider);
  
  final repo = ref.watch(screenshotRepositoryProvider);
  
  // Call repository with all filters
  return await repo.getFilteredScreenshots(
    searchQuery: query.isEmpty ? null : query,
    tags: tags,
    categoryId: categoryId,
    favoritesOnly: favoritesOnly,
  );
});
```

---

## Remaining TODO Items

### High Priority
- [x] Convert `_buildScreenshotsView` to ConsumerWidget (✅ via ScreenshotsView)
- [x] Wire `filteredScreenshotsProvider` to repository operations (✅ via local filtering)
- [x] Implement batch delete/favorite in ScreenshotProvider (✅ deleteScreenshots, favoriteScreenshots)
- [x] Wire file drop handler to `uploadScreenshot()` (✅ _handleFilesDropped)

### Medium Priority
- [x] Add SelectionToolbar to grid view (✅ Integrated in ScreenshotsView)
- [x] Implement multi-select in ScreenshotGrid (✅ selectedIds, onSelectionChanged)
- [x] Wire keyboard shortcuts (Delete, Cmd+A) (✅ GridKeyboardHandler)
- [x] Add loading/empty/error state rendering (✅ Provider.isLoading check)

### Low Priority
- [ ] Optimize image loading with lazy loading
- [ ] Add caching strategy
- [ ] Performance profiling with 500+ screenshots
- [ ] Accessibility improvements
- [ ] Category-based filtering in sidebar
- [ ] Undo/redo for batch operations

---

## Testing Checklist

- [ ] Search works in real-time
- [ ] Tag filters update grid
- [ ] Drag & drop imports files
- [ ] Cmd+V triggers upload dialog
- [ ] Multi-select with right-click works
- [ ] Delete/Favorite batch operations work
- [ ] Empty state displays when no matches
- [ ] Loading indicator shows during fetch
- [ ] Error view shows on failures

---

## Code References

### Key Files
- **Providers**: `lib/providers/screenshot_providers.dart`
- **Integration**: `lib/screens/home_screen.dart` (lines 216-280)
- **Grid**: `lib/widgets/screenshot_grid.dart`
- **Search**: `lib/widgets/screenshot_search_bar.dart`
- **Filters**: `lib/widgets/tag_filter_bar.dart`
- **Interactions**: `lib/widgets/grid_keyboard_handler.dart`, `screenshot_grid_drop_target.dart`, `selection_toolbar.dart`
- **States**: `lib/widgets/grid_*.dart` (empty/loading/error views)

### ScreenshotProvider Methods to Extend
```dart
class ScreenshotProvider extends ChangeNotifier {
  // Existing
  Future<void> uploadScreenshot(File file, /* ... */) { }
  
  // Need to add/extend:
  Future<void> deleteScreenshot(String id) { }  // For batch ops
  Future<void> favoriteScreenshot(String id, bool isFavorite) { }  // For batch ops
  List<Screenshot> getFiltered({
    String? searchQuery,
    List<String> tags,
    String? categoryId,
    bool favoritesOnly,
  }) { }  // For filter composition
}
```

---

## Quick Start Checklist

1. ✅ Architecture implemented
2. ✅ Components created & integrated
3. ✅ Wire filter providers to repository (Nov 27, 2025)
4. ✅ Add batch operation handlers (Nov 27, 2025)
5. ⚠️ Test all interactions
6. ⚠️ Performance optimization (if needed)

---

## Implementation Summary (Nov 27, 2025)

### What Was Integrated
1. **ScreenshotsView ConsumerWidget** - Bridge between old Provider pattern and Riverpod
   - Watches ScreenshotProvider via context
   - Manages Riverpod filter state (searchQuery, selectedTags, favorites)
   - Local filtering based on active filter state

2. **Batch Operations**
   - `deleteScreenshots()` - Delete multiple screenshots with error handling
   - `favoriteScreenshots()` - Add/remove multiple favorites
   - Selection toolbar with visual feedback

3. **File Drop Handler**
   - Accepts dropped image files (jpg, png, gif, webp)
   - Batch uploads with success/failure counting
   - Shows completion dialog with results

4. **Selection Management**
   - Multi-select via Riverpod StateProvider
   - Keyboard shortcuts: Cmd+A (select all), Delete (batch delete)
   - Selection toolbar auto-hides when empty

### Files Modified/Created
- `lib/widgets/screenshots_view.dart` - New ConsumerWidget for integration
- `lib/models/screenshot.dart` - Added isFavorite field
- `lib/providers/screenshot_provider.dart` - Added batch operations
- `lib/widgets/screenshot_grid.dart` - Added selection support
- `lib/screens/home_screen.dart` - Refactored to use ScreenshotsView

### State Management Architecture
```
Riverpod Providers (Filter State)
├── searchQueryProvider
├── selectedTagsProvider
├── showFavoritesOnlyProvider
├── selectedScreenshotsProvider
└── gridColumnsProvider

ScreenshotsView (ConsumerWidget)
├── Watches: ScreenshotProvider (via context.watch)
├── Watches: Riverpod filters
├── Local filtering logic
└── Callbacks to ScreenshotProvider for mutations
```

### Next Steps
1. Test all interactions in the running app
2. Add category-based filtering to sidebar
3. Implement lazy loading for 500+ screenshots
4. Add undo/redo for batch operations

---

## Notes

- All new widgets follow macOS design patterns (Cupertino)
- Riverpod providers are reactive (updates cascade automatically)
- Search and filter state is already managed by Riverpod (StateProviders)
- Just need to implement the repository layer and wire the callbacks
- Backward compatible with existing ChangeNotifier pattern (Provider package)

---

## Support

For questions about the implementation, refer to:
- `GRID_MODERNIZATION.md` - Full plan & architecture
- `GRID_IMPLEMENTATION_SUMMARY.md` - Technical details
- Individual widget documentation in source files
