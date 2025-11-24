import 'dart:io';
import 'package:flutter/foundation.dart';
import '../models/screenshot.dart';
import '../models/design_specification.dart';
import '../services/database_service.dart';
import '../services/file_storage_service.dart';
import '../services/image_analysis_service.dart';
import '../services/export_service.dart';
import '../repositories/screenshot_repository.dart';
import 'settings_provider.dart';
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

  ScreenshotProvider({
    required DatabaseService databaseService,
    required SettingsProvider settingsProvider,
  }) : _databaseService = databaseService {
    _analysisService = ImageAnalysisService()..initialize(settingsProvider);
    _repository = ScreenshotRepository(_databaseService);
    loadScreenshots();
  }

  List<Screenshot> get screenshots => _screenshots;
  bool get isLoading => _isLoading;
  String? get searchQuery => _searchQuery;
  List<String> get selectedTags => _selectedTags;
  List<String> get selectedCategories => _selectedCategories;

  Future<void> loadScreenshots() async {
    _isLoading = true;
    notifyListeners();

    try {
      _screenshots = await _repository.getAllScreenshots(
        tags: _selectedTags.isEmpty ? null : _selectedTags,
        categories: _selectedCategories.isEmpty ? null : _selectedCategories,
        titleQuery: _searchQuery,
      );
    } catch (e) {
      debugPrint('Error loading screenshots: $e');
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
      final imagePath = await _fileStorageService.saveImage(imageFile);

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
      await _analysisService.generateThumbnail(imagePath, thumbnailPath);

      // Start image analysis in background
      _analyzeScreenshotInBackground(screenshot);

      // Reload screenshots
      await loadScreenshots();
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

      // Auto-generate Title and Description if missing
      if (screenshot.title == null ||
          screenshot.title!.isEmpty ||
          screenshot.title == 'Untitled') {
        debugPrint('Auto-generating title and summary...');
        final titleAndSummary = await _analysisService
            .generateTitleAndSummary(screenshot.imagePath);

        if (titleAndSummary['title']?.isNotEmpty == true) {
          String? newDescription = screenshot.description;
          if (newDescription == null ||
              newDescription.isEmpty ||
              newDescription == 'No description') {
            newDescription = titleAndSummary['description'];
          }

          final updatedScreenshot = screenshot.copyWith(
            title: titleAndSummary['title'],
            description: newDescription,
          );

          await _repository.updateScreenshot(updatedScreenshot);
          debugPrint(
              'Screenshot updated with auto-generated title: ${titleAndSummary['title']}');

          // Notify listeners to update UI
          await loadScreenshots();
        }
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
    } catch (e) {
      debugPrint('Error deleting screenshot: $e');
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
    loadScreenshots();
  }

  void setSelectedTags(List<String> tags) {
    _selectedTags = tags;
    loadScreenshots();
  }

  void setSelectedCategories(List<String> categories) {
    _selectedCategories = categories;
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
