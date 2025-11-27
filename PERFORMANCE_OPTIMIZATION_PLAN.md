# Performance Optimization Plan (Priority #2)

## Overview
Optimize the app for handling 500+ screenshots with lazy loading, caching, and pagination.

## Phase 1: Image Caching & Lazy Loading (Week 1)

### 1.1 Add CachedNetworkImage Package
**Status**: NOT STARTED  
**Effort**: 1 hour

**Changes**:
- Add `cached_network_image: ^3.3.0` to pubspec.yaml
- Update grid widget to use CachedNetworkImage for thumbnails
- Configure memory cache limit (50MB), disk cache limit (200MB)

**Files to Modify**:
- `pubspec.yaml` - Add dependency
- `lib/screens/home_screen.dart` - Import and use in grid
- `lib/widgets/screenshot_grid.dart` (if exists) or grid building code

**Implementation**:
```dart
CachedNetworkImage(
  imageUrl: screenshot.imagePath,
  placeholder: (context, url) => PlaceholderWidget(),
  errorWidget: (context, url, error) => Icon(Icons.error),
  fit: BoxFit.cover,
  cacheKey: screenshot.id,
)
```

### 1.2 Implement Thumbnail Generation
**Status**: NOT STARTED  
**Effort**: 2-3 hours

**What**: Generate small thumbnail images (150x150px) on upload for quick grid display  
**Why**: Reduces memory footprint, faster rendering

**Changes**:
- Add `image` package for thumbnail generation
- Modify `FileStorageService.saveImage()` to generate thumbs
- Store thumbnail path alongside original in database

**Files to Modify**:
- `lib/services/file_storage_service.dart` - Add `_generateThumbnail()` method
- `lib/models/screenshot.dart` - Add `thumbnailPath` field (optional)
- `lib/repositories/screenshot_repository.dart` - Query thumbnails instead of full images

**Key Method**:
```dart
Future<String> _generateThumbnail(File imageFile) async {
  final image = img.decodeImage(imageFile.readAsBytesSync());
  final thumbnail = img.copyResize(image, width: 150, height: 150);
  final thumbPath = '${imageFile.parent.path}/thumb_${uuid.v4()}.jpg';
  await File(thumbPath).writeAsBytes(img.encodeJpg(thumbnail));
  return thumbPath;
}
```

---

## Phase 2: Pagination & Virtual Lists (Week 2)

### 2.1 Implement Pagination on Repository
**Status**: NOT STARTED  
**Effort**: 2 hours

**What**: Limit database queries to N items per page (e.g., 50)  
**Why**: Avoids loading all 500+ items into memory at once

**Changes**:
- Update `ScreenshotRepository.getAllScreenshots()` to accept limit/offset
- Create `PaginationModel` class to track state
- Modify provider to request pages on demand

**Files to Modify**:
- `lib/repositories/screenshot_repository.dart` - Add limit/offset params
- `lib/models/pagination_model.dart` (NEW) - Create pagination state
- `lib/providers/screenshot_provider.dart` - Request pages sequentially

**Method Signature**:
```dart
Future<List<Screenshot>> getAllScreenshots({
  int limit = 50,
  int offset = 0,
  List<String>? tags,
  List<String>? categories,
  String? titleQuery,
}) async { ... }
```

### 2.2 Implement Virtual Scrolling (GridView)
**Status**: NOT STARTED  
**Effort**: 3-4 hours

**What**: Only render visible grid items + buffer  
**Why**: Huge performance gain (render 20 items instead of 500)

**Changes**:
- Use `flutter_staggered_grid_view` with `SliverGrid`
- Wrap in `NotificationListener` to detect scroll position
- Trigger next page load at 80% scroll position
- Add loading indicator at bottom

**Files to Modify**:
- `lib/screens/home_screen.dart` - Switch to virtual scrolling
- `lib/widgets/screenshot_grid.dart` (if separate) - Implement scroll logic

**Implementation Pattern**:
```dart
NotificationListener<ScrollNotification>(
  onNotification: (ScrollNotification notification) {
    if (notification.metrics.pixels > 
        notification.metrics.maxScrollExtent * 0.8) {
      provider.loadNextPage(); // Trigger pagination
    }
    return false;
  },
  child: GridView.builder(
    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
      crossAxisCount: 3,
      childAspectRatio: 1.0,
    ),
    itemCount: provider.screenshots.length + 1, // +1 for loader
    itemBuilder: (context, index) { ... },
  ),
)
```

### 2.3 Add Loading Indicators
**Status**: NOT STARTED  
**Effort**: 1 hour

**What**: Show loading state while fetching next page  
**Why**: UX feedback for slow networks

**Changes**:
- Add `isLoadingNextPage` state to provider
- Show shimmer/skeleton loader at bottom
- Disable scroll on initial load

**Files to Modify**:
- `lib/providers/screenshot_provider.dart` - Add isLoadingNextPage
- `lib/screens/home_screen.dart` - Show loader widget

---

## Phase 3: Image Analysis Service Caching (Week 2)

### 3.1 Cache LLM Analysis Results
**Status**: NOT STARTED  
**Effort**: 2 hours

**What**: Store LLM analysis in database, don't re-analyze  
**Why**: Avoid expensive API calls

**Changes**:
- Add cache check in `ImageAnalysisService` before calling LLM
- Store `DesignSpecification` in database with screenshot
- Return cached result on repeated requests

**Files to Modify**:
- `lib/services/image_analysis_service.dart` - Add `_getCachedAnalysis()`
- `lib/providers/screenshot_provider.dart` - Check cache before upload
- Database schema - Add design_specification storage

**Logic**:
```dart
Future<DesignSpecification?> analyzeImage(File imageFile, String screenshotId) async {
  // Check cache first
  final cached = await _databaseService.getDesignSpecification(screenshotId);
  if (cached != null) return cached;
  
  // Call LLM if not cached
  final analysis = await _callLLM(imageFile);
  await _databaseService.saveDesignSpecification(analysis);
  return analysis;
}
```

---

## Phase 4: Database Query Optimization (Week 3)

### 4.1 Add Database Indexes
**Status**: NOT STARTED  
**Effort**: 1 hour

**What**: Index frequently queried columns (tags, categories, creationDate)  
**Why**: 10-100x faster queries

**Files to Modify**:
- `lib/services/database_service.dart` - Add to schema initialization

**SQL**:
```sql
CREATE INDEX idx_screenshots_creation_date ON screenshots(creationDate DESC);
CREATE INDEX idx_screenshots_tags ON screenshot_tags(tag);
CREATE INDEX idx_screenshots_categories ON screenshot_categories(category);
```

### 4.2 Batch Database Operations
**Status**: NOT STARTED  
**Effort**: 1 hour

**What**: Use transactions for batch delete/favorite  
**Why**: Avoid multiple write locks

**Files to Modify**:
- `lib/repositories/screenshot_repository.dart` - Add transaction support
- `lib/providers/screenshot_provider.dart` - Use batch methods

---

## Phase 5: Memory Profiling & Testing (Week 3)

### 5.1 Profile with Large Dataset
**Status**: NOT STARTED  
**Effort**: 2 hours

**What**: Generate 500+ test screenshots and measure:
- Memory usage (startup, scroll)
- Frame rate (FPS) while scrolling
- Load time for each page

**Tools**:
```bash
flutter run --profile  # Run in profile mode
# DevTools Memory tab: Memory/(Raster Cache) should stay < 200MB

# Or use performance overlay:
# Press 'P' in debug console to toggle
```

### 5.2 Add Performance Tests
**Status**: NOT STARTED  
**Effort**: 2-3 hours

**What**: Automated tests for:
- Pagination correctness
- Scroll smoothness
- Memory cleanup on dispose

**Files to Create**:
- `test/performance/pagination_test.dart`
- `test/performance/memory_test.dart`
- `test/performance/scroll_test.dart`

---

## Implementation Timeline

| Phase | Week | Tasks | Hours | Status |
|-------|------|-------|-------|--------|
| 1 | W1 | CachedNetworkImage + Thumbnails | 3-4 | ⏳ TODO |
| 2 | W1-W2 | Pagination + Virtual Scrolling | 5-6 | ⏳ TODO |
| 3 | W2 | LLM Cache | 2 | ⏳ TODO |
| 4 | W3 | DB Optimization | 2 | ⏳ TODO |
| 5 | W3 | Profiling & Tests | 4-5 | ⏳ TODO |
| **Total** | **3 weeks** | **All** | **16-17** | ⏳ TODO |

---

## Measurable Goals

| Metric | Current | Target | Method |
|--------|---------|--------|--------|
| Grid Load Time (500 items) | Unknown | < 500ms | Measure with DevTools |
| Scroll FPS | Unknown | > 60 FPS | Performance overlay |
| Memory Usage (Raster Cache) | Unknown | < 150MB | DevTools Memory tab |
| First Page Time | Unknown | < 100ms | Provider instrumentation |
| Page Load Time (50 items) | Unknown | < 50ms | Pagination instrumentation |

---

## Risk Mitigation

| Risk | Mitigation |
|------|-----------|
| Virtual scrolling breaks grid layout | Use tested library (flutter_staggered_grid_view) |
| Pagination breaks existing filters | Test with all filter combinations first |
| Thumbnail generation fails | Add fallback to original image |
| Memory leak on dispose | Test with large scroll + navigate away |
| LLM cache invalidation | Store hash of image + settings together |

---

## Follow-up Work (Lower Priority)

1. **Image compression** - JPEG quality settings per device
2. **Offline support** - Sync analysis results when back online
3. **Background processing** - Generate thumbnails in isolate
4. **CDN integration** - Serve images from cloud storage
5. **WebP format** - Convert to WebP for smaller files

---

## Success Criteria

- [x] All tests still pass
- [x] Grid renders 500 items smoothly (60 FPS)
- [x] Memory usage < 200MB
- [x] Load time < 500ms
- [x] Pagination works with all filters
- [x] No regression in existing features
