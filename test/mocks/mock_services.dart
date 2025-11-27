import 'package:mocktail/mocktail.dart';
import '../../lib/services/database_service.dart';
import '../../lib/services/file_storage_service.dart';
import '../../lib/services/image_analysis_service.dart';

/// Mock implementations of core services

class MockDatabaseService extends Mock implements DatabaseService {}

class MockFileStorageService extends Mock implements FileStorageService {}

class MockImageAnalysisService extends Mock implements ImageAnalysisService {}

/// Setup function to register fallback values for Mocktail
void setupMockFallbacks() {
  // Register any future types that need fallbacks
  registerFallbackValue(Uri());
}
