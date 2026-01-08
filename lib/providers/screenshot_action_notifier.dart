import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/screenshot.dart';
import '../repositories/screenshot_repository.dart';
import '../services/file_storage_service.dart';
import '../services/image_analysis_service.dart';
import 'screenshot_providers.dart'; // For accessing other providers

class ScreenshotActionNotifier extends AsyncNotifier<void> {
  @override
  Future<void> build() async {
    // No initial state to build
  }

  Future<void> uploadScreenshot({
    required File file,
    String? title,
    String? description,
    List<String> tags = const [],
    List<String> categories = const [],
    String? sourceUrl,
    bool isFavorite = false,
  }) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(screenshotRepositoryProvider);
      final fileStorageService = ref.read(fileStorageServiceProvider);

      final String id = DateTime.now().millisecondsSinceEpoch.toString();
      final String imagePath = await fileStorageService.saveFile(file);

      final screenshot = Screenshot(
        id: id,
        title: title,
        description: description,
        imagePath: imagePath,
        creationDate: DateTime.now(),
        sourceUrl: sourceUrl,
        uploadTimestamp: DateTime.now(),
        tags: tags,
        categories: categories,
        isFavorite: isFavorite,
      );

      await repository.insertScreenshot(screenshot);

      // Trigger image analysis in the background
      _analyzeScreenshotInBackground(screenshot);

      // Invalidate the screenshots provider to trigger a rebuild with the new data
      ref.invalidate(screenshotsProvider);
      ref.invalidate(filteredScreenshotsProvider);
      ref.invalidate(allTagsProvider);
      ref.invalidate(allCategoriesProvider);

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> _analyzeScreenshotInBackground(Screenshot screenshot) async {
    try {
      final analysisService = ref.read(imageAnalysisServiceProvider);
      final repository = ref.read(screenshotRepositoryProvider);

      debugPrint('Analyzing image: ${screenshot.imagePath}');

      // 1. Generate Design Specification
      final designSpec = await analysisService.analyzeImage(
        screenshot.imagePath,
        screenshot.id,
      );
      await repository.insertDesignSpecification(designSpec);
      debugPrint('Design spec inserted for ${screenshot.id}');

      // 2. Auto-generate Title and Description
      debugPrint('Auto-generating title and summary...');
      final titleAndSummary =
          await analysisService.generateTitleAndSummary(screenshot.imagePath);

      // 3. Auto-generate Tags
      debugPrint('Auto-generating tags...');
      final generatedTags =
          await analysisService.generateTags(screenshot.imagePath);

      // Prepare updates
      String? newTitle = screenshot.title;
      String? newDescription = screenshot.description;
      List<String> newTags = List.from(screenshot.tags);

      // Update Title if empty or not provided
      if ((newTitle == null || newTitle.isEmpty) &&
          titleAndSummary['title']?.isNotEmpty == true) {
        newTitle = titleAndSummary['title'];
      }

      // Update Description if empty
      if ((newDescription == null || newDescription.isEmpty) &&
          titleAndSummary['description']?.isNotEmpty == true) {
        newDescription = titleAndSummary['description'];
      }

      // Update Tags (Merge unique)
      if (generatedTags.isNotEmpty) {
        final existingTagsSet = newTags.toSet();
        existingTagsSet.addAll(generatedTags);
        newTags = existingTagsSet.toList();
      }

      // Apply updates if any change detected
      if (newTitle != screenshot.title ||
          newDescription != screenshot.description ||
          newTags.length != screenshot.tags.length) {
        final updatedScreenshot = screenshot.copyWith(
          title: newTitle,
          description: newDescription,
          tags: newTags,
        );

        await repository.updateScreenshot(updatedScreenshot);
        debugPrint('Screenshot metadata updated for ${screenshot.id}');

        // Invalidate providers to reflect metadata changes in UI
        ref.invalidate(screenshotsProvider);
        ref.invalidate(filteredScreenshotsProvider);
        ref.invalidate(allTagsProvider);
        ref.invalidate(allCategoriesProvider);
      }
    } catch (e) {
      debugPrint('Error in background analysis for ${screenshot.id}: $e');
    }
  }

  Future<void> analyzeScreenshot(String screenshotId) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(screenshotRepositoryProvider);
      final screenshot = await repository.getScreenshotById(screenshotId);

      if (screenshot != null) {
        await _analyzeScreenshotInBackground(screenshot);
      }

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }

  Future<void> updateScreenshotFavoriteStatus(
      String screenshotId, bool isFavorite) async {
    state = const AsyncLoading();
    try {
      final repository = ref.read(screenshotRepositoryProvider);
      await repository.updateScreenshotFavoriteStatus(screenshotId, isFavorite);

      // Invalidate providers to reflect the change
      ref.invalidate(screenshotsProvider);
      ref.invalidate(filteredScreenshotsProvider);

      state = const AsyncData(null);
    } catch (e, st) {
      state = AsyncError(e, st);
      rethrow;
    }
  }
}

final screenshotActionNotifierProvider =
    AsyncNotifierProvider<ScreenshotActionNotifier, void>(
  () => ScreenshotActionNotifier(),
);
