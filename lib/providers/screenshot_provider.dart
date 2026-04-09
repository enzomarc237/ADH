import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/screenshot.dart';
import '../models/design_specification.dart';
import '../services/database_service.dart';
import '../services/file_storage_service.dart';
import '../services/image_analysis_service.dart';
import '../services/export_service.dart';
import '../services/llm_service.dart';
import '../repositories/screenshot_repository.dart';
import 'settings_notifier_provider.dart';
import 'package:uuid/uuid.dart';

class ScreenshotProvider extends ChangeNotifier {
  final DatabaseService _databaseService;
  final FileStorageService _fileStorageService = FileStorageService();
  late final ImageAnalysisService _analysisService;
  late final ScreenshotRepository _repository;

  List<Screenshot> _screenshots = [];
  bool _isLoading = false;
  String? _searchQuery;
  List<String> _selectedTags = [];
  List<String> _selectedCategories = [];

  List<String> _tags = [];
  List<String> _categories = [];

  // Pagination
  int _pageSize = 50;
  int _currentPage = 0;
  int _totalCount = 0;
  bool _hasMorePages = true;

  ScreenshotProvider({
    required DatabaseService databaseService,
    required SettingsNotifier settingsProvider,
  }) : _databaseService = databaseService {
    final llmService = LlmService(settingsProvider);
    _analysisService = ImageAnalysisService(llmService);
    _repository = ScreenshotRepository(_databaseService);
    loadScreenshots();
    loadTagsAndCategories();
  }

  List<Screenshot> get screenshots => _screenshots;
  bool get isLoading => _isLoading;
  String? get searchQuery => _searchQuery;
  List<String> get selectedTags => _selectedTags;
  List<String> get selectedCategories => _selectedCategories;
  List<String> get tags => _tags;
  List<String> get categories => _categories;
  int get totalCount => _totalCount;
  bool get hasMorePages => _hasMorePages;
  int get pageSize => _pageSize;

  Future<void> loadTagsAndCategories() async {
    try {
      _tags = await _repository.getAllTags();
      _categories = await _repository.getAllCategories();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading tags and categories: $e');
    }
  }

  Future<void> loadScreenshots() async {
    _currentPage = 0;
    _screenshots = [];
    _hasMorePages = true;
    await _loadPage(0);
  }

  Future<void> loadMoreScreenshots() async {
    if (!_hasMorePages || _isLoading) return;
    await _loadPage(_currentPage + 1);
  }

  Future<void> _loadPage(int page) async {
    _isLoading = true;
    notifyListeners();

    try {
      final offset = page * _pageSize;

      // Build filter params
      final tagsFilter = _selectedTags.isEmpty ? null : _selectedTags;
      final categoriesFilter =
          _selectedCategories.isEmpty ? null : _selectedCategories;
      final queryFilter = _searchQuery?.isEmpty ?? true ? null : _searchQuery;

      final screenshots = await _repository.getAllScreenshots(
        tags: tagsFilter,
        categories: categoriesFilter,
        titleQuery: queryFilter,
        limit: _pageSize,
        offset: offset,
      );

      // Filter out invalid screenshots (missing id or imagePath)
      final validScreenshots = screenshots
          .where((s) => s.id.isNotEmpty && s.imagePath.isNotEmpty)
          .toList();

      // Get total count for pagination (respects same filters)
      final totalCount = await _repository.getScreenshotsCount(
        tags: tagsFilter,
        categories: categoriesFilter,
        titleQuery: queryFilter,
      );

      _totalCount = totalCount;
      _currentPage = page;
      _screenshots.addAll(validScreenshots);
      _hasMorePages = (_currentPage + 1) * _pageSize < _totalCount;
    } catch (e) {
      debugPrint('Error loading page $page: $e');
      if (_currentPage == 0) {
        _screenshots = [];
      }
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> uploadScreenshot(
    File imageFile, {
    String? title,
    String? description,
    List<String>? tags,
    List<String>? categories,
    String? sourceUrl,
  }) async {
    try {
      // Save image file
      final imagePath = await _fileStorageService.saveFile(imageFile);

      // Create screenshot object
      final screenshot = Screenshot(
        id: const Uuid().v4(),
        title: title,
        description: description,
        imagePath: imagePath,
        creationDate: DateTime.now(),
        sourceUrl: sourceUrl,
        uploadTimestamp: DateTime.now(),
        tags: tags ?? [],
        categories: categories ?? [],
      );

      // Save to database
      await _repository.insertScreenshot(screenshot);

      // Generate thumbnail
      final thumbnailPath =
          await _fileStorageService.getThumbnailPath(imagePath);
      // Note: thumbnail generation is handled automatically in FileStorageService
      // await _analysisService.generateThumbnail(imagePath, thumbnailPath);

      // Start image analysis in background
      _analyzeScreenshotInBackground(screenshot);

      // Reload screenshots
      await loadScreenshots();
      await loadTagsAndCategories();
    } catch (e) {
      debugPrint('Error uploading screenshot: $e');
      rethrow;
    }
  }

  Future<void> _analyzeScreenshotInBackground(Screenshot screenshot) async {
    try {
      debugPrint('Analyzing image: ${screenshot.imagePath}');
      final designSpec = await _analysisService.analyzeImage(
        screenshot.imagePath,
        screenshot.id,
      );
      debugPrint('Design spec created with ID: ${designSpec.id}');
      debugPrint('Color palette size: ${designSpec.colorPalette.length}');
      debugPrint('UI components size: ${designSpec.uiComponents.length}');
      debugPrint('Typography size: ${designSpec.typography.length}');

      await _repository.insertDesignSpecification(designSpec);
      debugPrint('Design spec inserted into database');

      await _repository.insertDesignSpecification(designSpec);
      debugPrint('Design spec inserted into database');

      // Auto-generate Title and Description
      debugPrint('Auto-generating title and summary...');
      final titleAndSummary =
          await _analysisService.generateTitleAndSummary(screenshot.imagePath);

      // Auto-generate Tags
      debugPrint('Auto-generating tags...');
      final generatedTags =
          await _analysisService.generateTags(screenshot.imagePath);

      // Prepare updates
      String? newTitle = screenshot.title;
      String? newDescription = screenshot.description;
      List<String> newTags = List.from(screenshot.tags);

      // Update Title (Always overwrite as per user request)
      if (titleAndSummary['title']?.isNotEmpty == true) {
        newTitle = titleAndSummary['title'];
      }

      // Update Description (Always overwrite as per user request)
      if (titleAndSummary['description']?.isNotEmpty == true) {
        newDescription = titleAndSummary['description'];
      }

      // Update Tags (Merge unique)
      if (generatedTags.isNotEmpty) {
        final existingTagsSet = newTags.toSet();
        existingTagsSet.addAll(generatedTags);
        newTags = existingTagsSet.toList();
      }

      // Apply updates if any
      if (newTitle != screenshot.title ||
          newDescription != screenshot.description ||
          newTags.length != screenshot.tags.length) {
        final updatedScreenshot = screenshot.copyWith(
          title: newTitle,
          description: newDescription,
          tags: newTags,
        );

        await _repository.updateScreenshot(updatedScreenshot);
        debugPrint(
            'Screenshot updated with auto-generated metadata. Title: $newTitle, Tags: ${generatedTags.length} added');

        // Notify listeners to update UI
        await loadScreenshots();
        await loadTagsAndCategories();
      }
    } catch (e) {
      debugPrint('Error analyzing screenshot: $e');
    }
  }

  Future<void> updateScreenshot(Screenshot screenshot) async {
    try {
      await _repository.updateScreenshot(screenshot);
      await loadScreenshots();
    } catch (e) {
      debugPrint('Error updating screenshot: $e');
      rethrow;
    }
  }

  Future<void> analyzeScreenshot(String screenshotId) async {
    try {
      final screenshot = await _repository.getScreenshotById(screenshotId);
      if (screenshot != null) {
        debugPrint('Starting analysis for screenshot: ${screenshot.id}');
        await _analyzeScreenshotInBackground(screenshot);
        debugPrint('Analysis completed, reloading screenshots');
        await loadScreenshots();
      } else {
        debugPrint('Screenshot not found for ID: $screenshotId');
      }
    } catch (e) {
      debugPrint('Error analyzing screenshot: $e');
      rethrow;
    }
  }

  Future<void> deleteScreenshot(String id) async {
    try {
      final screenshot = _screenshots.firstWhere((s) => s.id == id);
      await _fileStorageService.deleteImage(screenshot.imagePath);
      await _repository.deleteScreenshot(id);
      await loadScreenshots();
      await loadTagsAndCategories();
    } catch (e) {
      debugPrint('Error deleting screenshot: $e');
      rethrow;
    }
  }

  /// Batch delete multiple screenshots
  Future<void> deleteScreenshots(List<String> ids) async {
    try {
      for (final id in ids) {
        try {
          final screenshot = _screenshots.firstWhere((s) => s.id == id);
          await _fileStorageService.deleteImage(screenshot.imagePath);
          await _repository.deleteScreenshot(id);
        } catch (e) {
          debugPrint('Error deleting screenshot $id: $e');
          // Continue with next item
        }
      }
      await loadScreenshots();
      await loadTagsAndCategories();
    } catch (e) {
      debugPrint('Error in batch delete: $e');
      rethrow;
    }
  }

  /// Mark a screenshot as favorite
  Future<void> favoriteScreenshot(String id, bool isFavorite) async {
    try {
      final screenshot = _screenshots.firstWhere((s) => s.id == id);
      final updated = screenshot.copyWith(isFavorite: isFavorite);
      await _repository.updateScreenshot(updated);
      await loadScreenshots();
    } catch (e) {
      debugPrint('Error favoriting screenshot: $e');
      rethrow;
    }
  }

  /// Batch favorite multiple screenshots
  Future<void> favoriteScreenshots(List<String> ids, bool isFavorite) async {
    try {
      for (final id in ids) {
        try {
          final screenshot = _screenshots.firstWhere((s) => s.id == id);
          final updated = screenshot.copyWith(isFavorite: isFavorite);
          await _repository.updateScreenshot(updated);
        } catch (e) {
          debugPrint('Error favoriting screenshot $id: $e');
          // Continue with next item
        }
      }
      await loadScreenshots();
    } catch (e) {
      debugPrint('Error in batch favorite: $e');
      rethrow;
    }
  }

  Future<Screenshot?> getScreenshotById(String id) async {
    return await _repository.getScreenshotById(id);
  }

  Future<DesignSpecification?> getDesignSpecification(
      String screenshotId) async {
    return await _repository.getDesignSpecification(screenshotId);
  }

  void setSearchQuery(String? query) {
    _searchQuery = query;
    // Reset pagination when filter changes
    loadScreenshots();
  }

  void setSelectedTags(List<String> tags) {
    _selectedTags = tags;
    // Reset pagination when filter changes
    loadScreenshots();
  }

  void setSelectedCategories(List<String> categories) {
    _selectedCategories = categories;
    // Reset pagination when filter changes
    loadScreenshots();
  }

  void clearFilters() {
    _searchQuery = null;
    _selectedTags = [];
    _selectedCategories = [];
    loadScreenshots();
  }

  ExportService createExportService() {
    return ExportService(_repository);
  }
}
