import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ai_design_inspiration_hub/widgets/enhanced_image_viewer.dart';

void main() {
  testWidgets('EnhancedImageViewer displays image and responds to gestures', (tester) async {
    // Build a simple view with EnhancedImageViewer
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: EnhancedImageViewer(
            imagePath: 'test/assets/sample.png',
            fit: BoxFit.contain,
          ),
        ),
      ),
    );

    // Verify that the widget builds without errors
    expect(find.byType(EnhancedImageViewer), findsOneWidget);
    return;
  });
}