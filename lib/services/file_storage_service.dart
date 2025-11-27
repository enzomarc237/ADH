import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';
import 'package:image/image.dart' as img;

class FileStorageService {
  final _uuid = const Uuid();

  Future<String> get _imagesDirectory async {
    final appDir = await getApplicationSupportDirectory();
    final imagesDir = Directory(join(appDir.path, 'images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }
    return imagesDir.path;
  }

  Future<String> get _thumbnailsDirectory async {
    final appDir = await getApplicationSupportDirectory();
    final thumbsDir = Directory(join(appDir.path, 'thumbnails'));
    if (!await thumbsDir.exists()) {
      await thumbsDir.create(recursive: true);
    }
    return thumbsDir.path;
  }

  Future<String> saveImage(File imageFile) async {
    final imagesDir = await _imagesDirectory;
    final extension = imageFile.path.split('.').last;
    final filename = '${_uuid.v4()}.$extension';
    final newPath = join(imagesDir, filename);

    await imageFile.copy(newPath);
    
    // Generate thumbnail asynchronously
    unawaited(_generateThumbnail(newPath));
    
    return newPath;
  }

  Future<void> _generateThumbnail(String imagePath) async {
    try {
      final imageFile = File(imagePath);
      if (!await imageFile.exists()) return;

      // Read image bytes
      final bytes = await imageFile.readAsBytes();
      img.Image? image = img.decodeImage(bytes);
      if (image == null) return;

      // Resize to 150x150 for thumbnail
      final thumbnail = img.copyResize(image,
          width: 150,
          height: 150,
          interpolation: img.Interpolation.linear);

      // Save thumbnail
      final thumbPath = await getThumbnailPath(imagePath);
      final thumbFile = File(thumbPath);
      await thumbFile.writeAsBytes(img.encodePng(thumbnail));
    } catch (e) {
      debugPrint('Error generating thumbnail for $imagePath: $e');
    }
  }

  Future<String> getThumbnailPath(String imagePath) async {
    final thumbsDir = await _thumbnailsDirectory;
    final imageName = basename(imagePath);
    final nameWithoutExt = imageName.split('.').first;
    return join(thumbsDir, '${nameWithoutExt}_thumb.png');
  }

  Future<void> deleteImage(String imagePath) async {
    final file = File(imagePath);
    if (await file.exists()) {
      await file.delete();
    }

    // Also delete thumbnail if exists
    final thumbnailPath = await getThumbnailPath(imagePath);
    final thumbFile = File(thumbnailPath);
    if (await thumbFile.exists()) {
      await thumbFile.delete();
    }
  }

  Future<bool> imageExists(String imagePath) async {
    final file = File(imagePath);
    return await file.exists();
  }

  Future<void> clearAllFiles() async {
    try {
      // Clear images directory
      final imagesDir = Directory(await _imagesDirectory);
      if (await imagesDir.exists()) {
        await imagesDir.delete(recursive: true);
        await imagesDir.create(recursive: true);
      }

      // Clear thumbnails directory
      final thumbsDir = Directory(await _thumbnailsDirectory);
      if (await thumbsDir.exists()) {
        await thumbsDir.delete(recursive: true);
        await thumbsDir.create(recursive: true);
      }
    } catch (e) {
      debugPrint('Error clearing files: $e');
    }
  }
}
