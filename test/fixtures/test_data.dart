import '../../lib/models/screenshot.dart';
import '../../lib/models/design_specification.dart';

/// Test fixture data for unit and widget tests

/// Creates a test Screenshot with optional overrides
Screenshot createTestScreenshot({
  String? id,
  String? title,
  String? description,
  String? imagePath,
  DateTime? creationDate,
  List<String>? tags,
  bool? isFavorite,
}) {
  return Screenshot(
    id: id ?? 'test-screenshot-${DateTime.now().millisecondsSinceEpoch}',
    title: title ?? 'Test Screenshot',
    description: description ?? 'A test screenshot for unit testing',
    imagePath: imagePath ?? '/tmp/test-image.png',
    creationDate: creationDate ?? DateTime.now(),
    sourceUrl: 'https://example.com/screenshot',
    uploadTimestamp: DateTime.now(),
    tags: tags ?? ['test', 'fixture'],
    isFavorite: isFavorite ?? false,
  );
}

/// Creates a list of test Screenshots
List<Screenshot> createTestScreenshots({
  int count = 5,
  String? titlePrefix,
  List<String>? commonTags,
}) {
  return List.generate(count, (index) {
    return createTestScreenshot(
      id: 'screenshot-$index',
      title: '${titlePrefix ?? 'Screenshot'} $index',
      tags: commonTags ?? ['test', 'fixture-$index'],
    );
  });
}

/// Common test data
final testScreenshots = {
  'dashboard': createTestScreenshot(
    id: 'dash-1',
    title: 'Dashboard UI',
    description: 'Modern dashboard with charts',
    tags: ['dashboard', 'ui', 'dark-mode'],
  ),
  'login': createTestScreenshot(
    id: 'login-1',
    title: 'Login Screen',
    description: 'Minimal login interface',
    tags: ['login', 'form', 'minimal'],
  ),
  'profile': createTestScreenshot(
    id: 'profile-1',
    title: 'User Profile',
    description: 'Profile card design',
    tags: ['profile', 'card', 'user'],
    isFavorite: true,
  ),
  'settings': createTestScreenshot(
    id: 'settings-1',
    title: 'Settings Page',
    description: 'Settings configuration panel',
    tags: ['settings', 'configuration'],
  ),
  'notification': createTestScreenshot(
    id: 'notif-1',
    title: 'Notification Center',
    description: 'Notification list view',
    tags: ['notification', 'ui'],
  ),
};
