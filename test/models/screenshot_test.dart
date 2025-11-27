import 'package:flutter_test/flutter_test.dart';
import '../../lib/models/screenshot.dart';

void main() {
  group('Screenshot Model', () {
    final now = DateTime.now();

    test('creates screenshot with all fields', () {
      final screenshot = Screenshot(
        id: 'test-id',
        title: 'Test Title',
        description: 'Test Description',
        imagePath: '/path/to/image.png',
        creationDate: now,
        sourceUrl: 'https://example.com',
        uploadTimestamp: now,
        tags: ['tag1', 'tag2'],
        isFavorite: true,
      );

      expect(screenshot.id, equals('test-id'));
      expect(screenshot.title, equals('Test Title'));
      expect(screenshot.description, equals('Test Description'));
      expect(screenshot.imagePath, equals('/path/to/image.png'));
      expect(screenshot.creationDate, equals(now));
      expect(screenshot.sourceUrl, equals('https://example.com'));
      expect(screenshot.uploadTimestamp, equals(now));
      expect(screenshot.tags, equals(['tag1', 'tag2']));
      expect(screenshot.isFavorite, isTrue);
    });

    test('converts to JSON and back', () {
      final original = Screenshot(
        id: 'test-id',
        title: 'Test Title',
        description: 'Test Description',
        imagePath: '/path/to/image.png',
        creationDate: now,
        sourceUrl: 'https://example.com',
        uploadTimestamp: now,
        tags: ['tag1', 'tag2'],
        isFavorite: true,
      );

      final json = original.toJson();
      final fromJson = Screenshot.fromJson(json);

      expect(fromJson.id, equals(original.id));
      expect(fromJson.title, equals(original.title));
      expect(fromJson.description, equals(original.description));
      expect(fromJson.imagePath, equals(original.imagePath));
      expect(fromJson.tags, equals(original.tags));
      expect(fromJson.isFavorite, equals(original.isFavorite));
    });

    test('handles null optional fields', () {
      final screenshot = Screenshot(
        id: 'test-id',
        title: null,
        description: null,
        imagePath: '/path/to/image.png',
        creationDate: now,
        sourceUrl: null,
        uploadTimestamp: now,
        tags: [],
        isFavorite: false,
      );

      expect(screenshot.title, isNull);
      expect(screenshot.description, isNull);
      expect(screenshot.sourceUrl, isNull);
      expect(screenshot.tags, isEmpty);
    });

    test('equality works correctly', () {
      final screenshot1 = Screenshot(
        id: 'test-id',
        title: 'Test',
        description: 'Desc',
        imagePath: '/path/to/image.png',
        creationDate: now,
        sourceUrl: null,
        uploadTimestamp: now,
        tags: ['tag1'],
        isFavorite: false,
      );

      final screenshot2 = Screenshot(
        id: 'test-id',
        title: 'Test',
        description: 'Desc',
        imagePath: '/path/to/image.png',
        creationDate: now,
        sourceUrl: null,
        uploadTimestamp: now,
        tags: ['tag1'],
        isFavorite: false,
      );

      expect(screenshot1, equals(screenshot2));
    });

    test('isFavorite field is persisted', () {
      final favorite = Screenshot(
        id: 'fav-1',
        title: 'Favorite',
        imagePath: '/path/to/image.png',
        creationDate: now,
        uploadTimestamp: now,
        isFavorite: true,
      );

      final notFavorite = Screenshot(
        id: 'not-fav-1',
        title: 'Not Favorite',
        imagePath: '/path/to/image.png',
        creationDate: now,
        uploadTimestamp: now,
        isFavorite: false,
      );

      expect(favorite.isFavorite, isTrue);
      expect(notFavorite.isFavorite, isFalse);

      // Test round-trip
      expect(
        Screenshot.fromJson(favorite.toJson()).isFavorite,
        isTrue,
      );
      expect(
        Screenshot.fromJson(notFavorite.toJson()).isFavorite,
        isFalse,
      );
    });
  });
}
