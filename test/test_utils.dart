import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

/// Test utilities and common test helpers

/// Finds a widget by type in the widget tree
Widget findWidgetByType<T>(WidgetTester tester) {
  final Finder finder = find.byType(T);
  expect(finder, findsWidgets);
  return tester.widget<Widget>(finder.first);
}

/// Waits for a Future to complete and pumps the widget
Future<void> pumpUntilFound(
  WidgetTester tester,
  Finder finder, {
  Duration timeout = const Duration(seconds: 5),
}) async {
  final end = DateTime.now().add(timeout);
  do {
    await tester.pumpAndSettle();
    if (finder.evaluate().isNotEmpty) return;
    await Future.delayed(const Duration(milliseconds: 100));
  } while (DateTime.now().isBefore(end));
  
  expect(finder, findsWidgets, reason: 'Widget not found within timeout');
}

/// Mock class factories
class MockBuildContext extends Mock implements BuildContext {}

class MockNavigatorObserver extends Mock implements NavigatorObserver {}

/// Test data factories
class TestDataFactory {
  static const String testScreenshotId = 'test-screenshot-id';
  static const String testScreenshotPath = '/tmp/test-screenshot.png';
  static const String testTag = 'test-tag';
  static const String testCategory = 'test-category';
}

/// Widget test helper - wraps widget with necessary providers/scaffolding
Widget wrapWithMaterialApp(Widget widget) {
  return MaterialApp(
    home: Scaffold(
      body: widget,
    ),
  );
}
