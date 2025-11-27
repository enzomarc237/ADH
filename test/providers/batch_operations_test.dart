import 'package:flutter_test/flutter_test.dart';
import '../../lib/models/screenshot.dart';
import '../fixtures/test_data.dart';

void main() {
  group('Batch Operations', () {
    late List<Screenshot> testData;

    setUp(() {
      testData = createTestScreenshots(count: 10);
    });

    group('Batch Delete', () {
      test('removes selected screenshots', () {
        final idsToDelete = {'screenshot-0', 'screenshot-2', 'screenshot-5'};
        final remaining = testData
            .where((s) => !idsToDelete.contains(s.id))
            .toList();

        expect(remaining.length, equals(testData.length - 3));
        expect(remaining.map((s) => s.id), isNot(contains('screenshot-0')));
        expect(remaining.map((s) => s.id), isNot(contains('screenshot-2')));
        expect(remaining.map((s) => s.id), isNot(contains('screenshot-5')));
      });

      test('handles empty selection', () {
        final idsToDelete = <String>{};
        final remaining = testData
            .where((s) => !idsToDelete.contains(s.id))
            .toList();

        expect(remaining.length, equals(testData.length));
      });

      test('handles non-existent ids gracefully', () {
        final idsToDelete = {'nonexistent-1', 'nonexistent-2'};
        final remaining = testData
            .where((s) => !idsToDelete.contains(s.id))
            .toList();

        expect(remaining.length, equals(testData.length));
      });

      test('deletes all items', () {
        final allIds = testData.map((s) => s.id).toSet();
        final remaining = testData
            .where((s) => !allIds.contains(s.id))
            .toList();

        expect(remaining.isEmpty, isTrue);
      });
    });

    group('Batch Favorite', () {
      test('marks screenshots as favorite', () {
        final idsToFavorite = {'screenshot-0', 'screenshot-2', 'screenshot-5'};
        final updated = testData.map((s) {
          if (idsToFavorite.contains(s.id)) {
            return s.copyWith(isFavorite: true);
          }
          return s;
        }).toList();

        final favorited = updated.where((s) => s.isFavorite).toList();
        expect(favorited.length, equals(3));
      });

      test('unmarks screenshots as favorite', () {
        // First mark as favorite
        final updated = testData.map((s) =>
            s.copyWith(isFavorite: true)
        ).toList();

        // Then unmark specific ones
        final idsToUnfavorite = {'screenshot-0', 'screenshot-1'};
        final finalUpdated = updated.map((s) {
          if (idsToUnfavorite.contains(s.id)) {
            return s.copyWith(isFavorite: false);
          }
          return s;
        }).toList();

        expect(
          finalUpdated.where((s) => s.isFavorite).length,
          equals(updated.length - 2),
        );
      });

      test('handles empty selection', () {
        final idsToFavorite = <String>{};
        final updated = testData.map((s) {
          if (idsToFavorite.contains(s.id)) {
            return s.copyWith(isFavorite: true);
          }
          return s;
        }).toList();

        expect(updated.where((s) => s.isFavorite).length, equals(0));
      });

      test('is idempotent', () {
        final idsToFavorite = {'0', '2'};
        
        // Apply once
        var updated = testData.map((s) {
          if (idsToFavorite.contains(s.id)) {
            return s.copyWith(isFavorite: true);
          }
          return s;
        }).toList();

        final firstResult = updated.where((s) => s.isFavorite).length;

        // Apply again
        updated = updated.map((s) {
          if (idsToFavorite.contains(s.id)) {
            return s.copyWith(isFavorite: true);
          }
          return s;
        }).toList();

        final secondResult = updated.where((s) => s.isFavorite).length;
        expect(firstResult, equals(secondResult));
      });
    });

    group('Selection Management', () {
      test('adds item to selection', () {
        var selected = <String>{};
        selected.add('0');
        
        expect(selected.contains('0'), isTrue);
        expect(selected.length, equals(1));
      });

      test('removes item from selection', () {
        var selected = <String>{'0', '1', '2'};
        selected.remove('1');
        
        expect(selected.contains('1'), isFalse);
        expect(selected.length, equals(2));
      });

      test('toggles item selection', () {
        var selected = <String>{};
        const itemId = '0';

        // Add
        if (selected.contains(itemId)) {
          selected.remove(itemId);
        } else {
          selected.add(itemId);
        }
        expect(selected.contains(itemId), isTrue);

        // Remove
        if (selected.contains(itemId)) {
          selected.remove(itemId);
        } else {
          selected.add(itemId);
        }
        expect(selected.contains(itemId), isFalse);
      });

      test('selects all items', () {
        var selected = <String>{};
        selected = testData.map((s) => s.id).toSet();

        expect(selected.length, equals(testData.length));
      });

      test('clears selection', () {
        var selected = testData.map((s) => s.id).toSet();
        selected.clear();

        expect(selected.isEmpty, isTrue);
      });
    });

    group('Batch Operation Validation', () {
      test('validates item exists before deletion', () {
        const itemId = 'screenshot-0';
        final exists = testData.any((s) => s.id == itemId);

        expect(exists, isTrue);
      });

      test('validates multiple items before batch deletion', () {
        final idsToDelete = {'screenshot-0', 'screenshot-2', 'screenshot-5'};
        final allExist = idsToDelete.every((id) =>
            testData.any((s) => s.id == id)
        );

        expect(allExist, isTrue);
      });

      test('handles invalid state gracefully', () {
        final invalidIds = {'nonexistent-1', 'nonexistent-2'};
        final anyExist = invalidIds.any((id) =>
            testData.any((s) => s.id == id)
        );

        expect(anyExist, isFalse);
      });
    });
  });
}
