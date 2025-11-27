import 'package:flutter_test/flutter_test.dart';
import '../../lib/models/screenshot.dart';
import '../fixtures/test_data.dart';

void main() {
  group('Screenshot Filtering', () {
    late List<Screenshot> testData;

    setUp(() {
      testData = [
        testScreenshots['dashboard']!,
        testScreenshots['login']!,
        testScreenshots['profile']!,
        testScreenshots['settings']!,
        testScreenshots['notification']!,
      ];
    });

    group('Search filtering', () {
      test('filters by title (case-insensitive)', () {
        const query = 'dash';
        final filtered = testData.where((s) =>
            (s.title?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            (s.description?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();

        expect(filtered.length, equals(1));
        expect(filtered[0].title, equals('Dashboard UI'));
      });

      test('filters by description', () {
        const query = 'minimal';
        final filtered = testData.where((s) =>
            (s.title?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            (s.description?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();

        expect(filtered.length, equals(1));
        expect(filtered[0].title, equals('Login Screen'));
      });

      test('returns empty for non-matching query', () {
        const query = 'nonexistent';
        final filtered = testData.where((s) =>
            (s.title?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            (s.description?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();

        expect(filtered.length, equals(0));
      });

      test('returns all results for empty query', () {
        const query = '';
        final filtered = testData.where((s) =>
            query.isEmpty ||
            (s.title?.toLowerCase().contains(query.toLowerCase()) ?? false) ||
            (s.description?.toLowerCase().contains(query.toLowerCase()) ?? false)
        ).toList();

        expect(filtered.length, equals(testData.length));
      });
    });

    group('Tag filtering', () {
      test('filters by single tag', () {
        const selectedTags = ['dashboard'];
        final filtered = testData.where((s) =>
            selectedTags.isEmpty ||
            s.tags.any((tag) => selectedTags.contains(tag))
        ).toList();

        expect(filtered.length, equals(1));
        expect(filtered[0].title, equals('Dashboard UI'));
      });

      test('filters by multiple tags (OR logic)', () {
        const selectedTags = ['dashboard', 'form'];
        final filtered = testData.where((s) =>
            selectedTags.isEmpty ||
            s.tags.any((tag) => selectedTags.contains(tag))
        ).toList();

        expect(filtered.length, equals(2));
        expect(filtered.map((s) => s.title).toList(),
            containsAll(['Dashboard UI', 'Login Screen']));
      });

      test('returns all results when no tags selected', () {
        const selectedTags = <String>[];
        final filtered = testData.where((s) =>
            selectedTags.isEmpty ||
            s.tags.any((tag) => selectedTags.contains(tag))
        ).toList();

        expect(filtered.length, equals(testData.length));
      });
    });

    group('Favorites filtering', () {
      test('filters favorites only', () {
        const showFavoritesOnly = true;
        final filtered = testData.where((s) =>
            !showFavoritesOnly || s.isFavorite
        ).toList();

        expect(filtered.length, equals(1));
        expect(filtered[0].isFavorite, isTrue);
      });

      test('shows all when not filtering favorites', () {
        const showFavoritesOnly = false;
        final filtered = testData.where((s) =>
            !showFavoritesOnly || s.isFavorite
        ).toList();

        expect(filtered.length, equals(testData.length));
      });
    });

    group('Combined filtering', () {
      test('applies search + tag + favorites filters', () {
        const searchQuery = 'user';
        const selectedTags = ['card', 'ui'];
        const showFavoritesOnly = true;

        final filtered = testData.where((s) {
          // Search filter
          final matchesSearch = searchQuery.isEmpty ||
              (s.title?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false) ||
              (s.description?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false);

          // Tag filter
          final matchesTags = selectedTags.isEmpty ||
              s.tags.any((tag) => selectedTags.contains(tag));

          // Favorites filter
          final matchesFavorites = !showFavoritesOnly || s.isFavorite;

          return matchesSearch && matchesTags && matchesFavorites;
        }).toList();

        // Should match: Profile (has 'user' in title, has 'card' tag, is favorite)
        expect(filtered.length, equals(1));
        expect(filtered[0].title, equals('User Profile'));
      });

      test('returns empty when filters have no matches', () {
        const searchQuery = 'xyz';
        const selectedTags = ['nonexistent'];
        const showFavoritesOnly = true;

        final filtered = testData.where((s) {
          final matchesSearch = searchQuery.isEmpty ||
              (s.title?.toLowerCase().contains(searchQuery.toLowerCase()) ?? false);

          final matchesTags = selectedTags.isEmpty ||
              s.tags.any((tag) => selectedTags.contains(tag));

          final matchesFavorites = !showFavoritesOnly || s.isFavorite;

          return matchesSearch && matchesTags && matchesFavorites;
        }).toList();

        expect(filtered.isEmpty, isTrue);
      });
    });

    group('Sorting', () {
      test('sorts by creation date (newest first)', () {
        final now = DateTime.now();
        final screenshots = [
          createTestScreenshot(id: '1', creationDate: now.subtract(Duration(days: 3))),
          createTestScreenshot(id: '2', creationDate: now),
          createTestScreenshot(id: '3', creationDate: now.subtract(Duration(days: 1))),
        ];

        final sorted = List.from(screenshots)
          ..sort((a, b) => b.creationDate.compareTo(a.creationDate));

        expect(sorted[0].id, equals('2'));
        expect(sorted[1].id, equals('3'));
        expect(sorted[2].id, equals('1'));
      });

      test('sorts by title (alphabetical)', () {
        final sorted = List.from(testData)
          ..sort((a, b) => (a.title ?? '').compareTo(b.title ?? ''));

        expect(sorted[0].title, equals('Dashboard UI'));
        expect(sorted.last.title, equals('User Profile'));
      });
    });
  });
}
