# Test Suite

This directory contains unit tests, widget tests, and integration tests for the AI Design Inspiration Hub.

## Structure

```
test/
├── fixtures/
│   └── test_data.dart          # Test data factories and common test objects
├── mocks/
│   └── mock_services.dart      # Mock implementations of services
├── models/
│   └── screenshot_test.dart    # Unit tests for data models
├── providers/
│   ├── batch_operations_test.dart    # Batch operations logic tests
│   └── screenshot_filtering_test.dart # Filter composition tests
├── widgets/
│   └── (widget tests go here)
├── test_utils.dart             # Common test utilities
└── README.md
```

## Running Tests

### Run all tests
```bash
flutter test
```

### Run specific test file
```bash
flutter test test/models/screenshot_test.dart
```

### Run tests matching a pattern
```bash
flutter test --name "Screenshot"
```

### Run with coverage
```bash
flutter test --coverage
```

### Generate coverage report (requires lcov)
```bash
flutter test --coverage && genhtml coverage/lcov.info -o coverage/html
open coverage/html/index.html
```

## Test Categories

### Unit Tests (test/)
- **models/** - Data model serialization, equality, validation
- **providers/** - Business logic (filtering, sorting, batch operations)
- **services/** - Service layer logic (mocked)

### Widget Tests (test/widgets/)
- Grid rendering and interactions
- Form inputs and validation
- Dialog and error states

### Integration Tests (integration_test/)
- End-to-end workflows
- Multiple screens interaction
- Data persistence

## Test Data

Use the factories in `test/fixtures/test_data.dart` to create consistent test data:

```dart
import 'test/fixtures/test_data.dart';

// Create single screenshot
final screenshot = createTestScreenshot(
  id: 'my-id',
  title: 'My Title',
  tags: ['tag1', 'tag2'],
);

// Create list of screenshots
final screenshots = createTestScreenshots(count: 5);

// Use pre-built fixtures
final dashboard = testScreenshots['dashboard']!;
```

## Mocking

Use Mocktail for mocking:

```dart
import 'test/mocks/mock_services.dart';

final mockDb = MockDatabaseService();
when(() => mockDb.getAllScreenshots())
  .thenAnswer((_) async => testData);
```

## Best Practices

1. **Arrange-Act-Assert**: Structure tests clearly
2. **DRY**: Use setUp/tearDown for common initialization
3. **Descriptive Names**: Test names should clearly describe what's being tested
4. **One Assertion**: Prefer one logical assertion per test (use multiple tests)
5. **No Test Interdependence**: Tests should be independent

## Current Coverage

- ✅ Screenshot model (serialization, equality, hashCode)
- ✅ Filtering logic (search, tags, favorites, composition, sorting)
- ✅ Batch operations (delete, favorite, selection, validation)
- ⏳ Image analysis service (requires Flutter binding)
- ⏳ Provider state management (requires proper service initialization)
- ⏳ Widget rendering (requires full app context)
- ⏳ Error handling (partially covered in batch operations)

## Test Statistics

- **Unit Tests**: 35 passing
- **Test Files**: 5
- **Coverage Areas**: Models, Filtering, Batch Operations
- **Mock Framework**: Mocktail

## Architecture Notes

Tests are organized by concern:
- **models/**: Data model tests (serialization, equality)
- **providers/**: Business logic tests (filtering, batch operations)
- **fixtures/**: Reusable test data factories
- **mocks/**: Service mocks for unit testing

Widget/integration tests (requiring app initialization with real services) are documented but not fully implemented due to:
- Dependency injection complexity (DatabaseService, SettingsProvider)
- Async initialization (SharedPreferences, window manager)
- Recommended: Create integration_test/ directory for end-to-end tests

## Next Steps

1. Add integration tests in `integration_test/` (end-to-end workflows)
2. Test ImageAnalysisService with mocked LLM calls
3. Add provider state management tests with proper initialization
4. Test widget rendering with mock services  
5. Achieve 80%+ code coverage across core business logic

## Debugging Tests

### Verbose output
```bash
flutter test -v
```

### Stop on first failure
```bash
flutter test --fail-fast
```

### Run specific test group
```bash
flutter test --name "Batch"
```

### Debug in IDE
Set breakpoints in test files and run with debugger in VS Code/Android Studio.
