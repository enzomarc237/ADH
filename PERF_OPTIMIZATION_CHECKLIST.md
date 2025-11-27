# Performance Optimization - Quick Reference Checklist

## Phase 1: Image Caching & Lazy Loading ⏳

### Week 1 Setup
- [ ] Add to pubspec.yaml:
  ```yaml
  cached_network_image: ^3.3.0
  image: ^4.0.0  # For thumbnail generation
  ```
- [ ] Run `flutter pub get`
- [ ] Run tests to ensure no breakage

### Task 1: CachedNetworkImage Integration (30 min)
- [ ] Identify grid widget showing screenshots (likely `lib/screens/home_screen.dart`)
- [ ] Import `cached_network_image`
- [ ] Replace `Image.file()` with `CachedNetworkImage`
- [ ] Test on device with slow network

### Task 2: Thumbnail Generation (1.5 hours)
- [ ] Add `_generateThumbnail()` to `FileStorageService`
- [ ] Call from `saveImage()` method
- [ ] Add `thumbnailPath` optional field to `Screenshot` model
- [ ] Update database schema to store thumbnail path
- [ ] Modify `ScreenshotRepository` to query thumbnails

### Task 3: Cache Configuration (15 min)
- [ ] Set memory cache limit: 50MB
- [ ] Set disk cache limit: 200MB
- [ ] Test cache persistence across app restarts

---

## Phase 2: Pagination & Virtual Lists ⏳

### Task 1: Repository Pagination (1 hour)
- [ ] Add `limit` and `offset` parameters to `getAllScreenshots()`
- [ ] Implement SQL LIMIT/OFFSET in database query
- [ ] Create `test/performance/pagination_test.dart`
- [ ] Test: First page (0, 50), second page (50, 50), etc.

### Task 2: Pagination Model (30 min)
- [ ] Create `lib/models/pagination_model.dart`
- [ ] Fields: `currentPage`, `pageSize`, `totalCount`, `hasMore`
- [ ] Methods: `nextPage()`, `reset()`, `getOffset()`

### Task 3: Provider Updates (1.5 hours)
- [ ] Add `_currentPage` and `_pagination` fields to `ScreenshotProvider`
- [ ] Update `loadScreenshots()` to load one page at a time
- [ ] Add `loadNextPage()` method
- [ ] Add `isLoadingNextPage` getter

### Task 4: Virtual Scrolling (2 hours)
- [ ] In `home_screen.dart`, wrap GridView in `NotificationListener<ScrollNotification>`
- [ ] Detect scroll position: `notification.metrics.pixels > maxExtent * 0.8`
- [ ] Trigger `provider.loadNextPage()` when near bottom
- [ ] Test: Scroll to bottom, verify next page loads

### Task 5: Loading Indicators (30 min)
- [ ] Add loader widget at bottom of grid (last item)
- [ ] Show only when `provider.isLoadingNextPage`
- [ ] Use shimmer or circular progress indicator

**Test Cases**:
- [ ] Filter + pagination works together
- [ ] Scroll doesn't trigger multiple page loads
- [ ] Pagination preserves sort order
- [ ] Memory doesn't grow unbounded with scrolling

---

## Phase 3: LLM Analysis Caching ⏳

### Task 1: Cache Check (1 hour)
- [ ] Add `getCachedAnalysis(screenshotId)` to `ImageAnalysisService`
- [ ] Check database before calling LLM
- [ ] Return cached `DesignSpecification` if exists

### Task 2: Cache Storage (45 min)
- [ ] Add `saveDesignSpecification()` method to database
- [ ] Store after each LLM call
- [ ] Associate with screenshot via foreign key

### Task 3: Testing (15 min)
- [ ] Test: Upload same image twice, verify only one LLM call
- [ ] Test: Clear cache, verify LLM called again

---

## Phase 4: Database Optimization ⏳

### Task 1: Add Indexes (30 min)
In `DatabaseService.initialize()`:
```sql
CREATE INDEX IF NOT EXISTS idx_creation_date 
  ON screenshots(creationDate DESC);
CREATE INDEX IF NOT EXISTS idx_tag_lookup 
  ON screenshot_tags(tag);
CREATE INDEX IF NOT EXISTS idx_category_lookup 
  ON screenshot_categories(category);
```

### Task 2: Batch Transactions (30 min)
- [ ] Add `deleteScreenshotsTransaction()` method
- [ ] Wrap multiple deletes in single transaction
- [ ] Update `ScreenshotProvider.deleteScreenshots()` to use

**Test**: Batch delete 100 items, measure time before/after

---

## Phase 5: Profiling & Testing ⏳

### Task 1: Setup Test Data (1 hour)
- [ ] Create `test/performance/test_data_generator.dart`
- [ ] Generate 500 test screenshots with realistic data
- [ ] Add various tags and categories

### Task 2: Manual Profiling (1 hour)
```bash
# Terminal 1: Start app in profile mode
flutter run --profile

# Terminal 2: Open DevTools
dart devtools
# Navigate to Memory tab
```

**Measurements**:
- [ ] Raster cache memory at startup
- [ ] Memory growth while scrolling
- [ ] Memory cleanup when navigating away
- [ ] Frame rate while scrolling (should be 60 FPS)

### Task 3: Automated Tests (1.5 hours)
- [ ] Create `test/performance/pagination_test.dart`
  - Test page load order
  - Test filter + pagination
  - Test memory cleanup
  
- [ ] Create `test/performance/memory_test.dart`
  - Mock 500 screenshots
  - Verify no memory leaks
  
- [ ] Run with: `flutter test test/performance/`

### Task 4: Benchmarking (1 hour)
- [ ] Measure startup time
- [ ] Measure first page load time
- [ ] Measure scroll FPS
- [ ] Document baseline metrics
- [ ] Document optimized metrics

---

## Dependencies & Prerequisites

**Must Have**:
- [ ] Testing infrastructure complete (35 tests passing)
- [ ] All existing tests still pass after each phase
- [ ] No breaking changes to public APIs

**New Packages**:
- [ ] `cached_network_image` - Image caching
- [ ] `image` - Thumbnail generation

**Database Changes**:
- [ ] Schema migration for `thumbnail_path` column
- [ ] Indexes added to `screenshots` table
- [ ] Design specification cache table

---

## Success Criteria (All Must Pass)

- [ ] Grid with 500 items renders in < 500ms
- [ ] Scroll FPS > 60 consistently
- [ ] Raster cache memory < 150MB
- [ ] Initial page load < 100ms
- [ ] Page load < 50ms (after cache warm)
- [ ] All 35 existing tests still pass
- [ ] No regressions in existing features
- [ ] Filters work with pagination
- [ ] Pagination works with all sort orders
- [ ] No memory leaks on app close

---

## Rollback Plan (If Issues Arise)

**Issue**: Virtual scrolling breaks filter UI
- [ ] Revert to indexed scroll view
- [ ] Keep pagination in backend

**Issue**: Memory still too high
- [ ] Reduce page size from 50 to 25
- [ ] Add aggressive image compression

**Issue**: LLM cache conflicts with updates
- [ ] Don't cache full analysis
- [ ] Cache only OCR results

---

## Notes for Implementation

1. **Order Matters**: Do Phase 1 before Phase 2
   - Phase 1 reduces memory per item
   - Phase 2 reduces total items in memory
   - Combined effect is multiplicative

2. **Test as You Go**: Add tests after each task
   - Prevents surprises later
   - Easier to debug individual changes

3. **Measure Everything**: Use DevTools Memory tab
   - Before and after each phase
   - Document numbers for future optimization

4. **Communicate Changes**: Update API docs
   - Repository now has limit/offset
   - Provider now has `loadNextPage()`
   - Screenshot now has optional `thumbnailPath`

---

## Timeline Estimate

| Phase | Tasks | Hours | Dates |
|-------|-------|-------|-------|
| 1 | Setup, CachedNetworkImage, Thumbnails | 3-4 | Week 1 |
| 2 | Pagination, Virtual Scrolling, Loaders | 5-6 | Week 1-2 |
| 3 | LLM Cache | 2 | Week 2 |
| 4 | DB Optimization | 2 | Week 3 |
| 5 | Profiling & Tests | 4-5 | Week 3 |
| **Total** | **All** | **16-17** | **3 weeks** |

---

## After Performance Optimization

Next priorities (if needed):
1. **Category Filtering UI** - Wire existing category support
2. **Integration Tests** - Full app workflows
3. **Image Editing** - Basic crop/rotate
4. **Advanced Search** - Date ranges, color analysis
5. **Undo/Redo** - For batch operations
