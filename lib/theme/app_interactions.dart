import 'package:flutter/material.dart';

/// Interactive state and feedback system
/// Defines consistent interaction feedback across all interactive elements
class AppInteractions {
  /// Transition duration for micro-interactions (opacity, color)
  static const Duration microInteractionDuration = Duration(milliseconds: 150);

  /// Transition duration for scale/transform animations
  static const Duration scaleDuration = Duration(milliseconds: 200);

  /// Transition duration for large transitions (modals)
  static const Duration largeDuration = Duration(milliseconds: 300);

  /// Curves for different transition types
  static const Curve microInteractionCurve = Curves.easeOut;
  static const Curve scaleCurve = Curves.easeOut;
  static const Curve largeCurve = Curves.easeInOut;

  /// Scale factor for pressed/active state
  static const double pressedScale = 0.98;

  /// Opacity for hover state
  static const double hoverOpacity = 0.9;

  /// Opacity for disabled state
  static const double disabledOpacity = 0.5;

  /// Opacity for loading state
  static const double loadingOpacity = 0.7;

  /// Focus ring properties
  static const double focusRingWidth = 2.0;
  static const double focusRingOffset = 4.0;
  static const double focusRingOpacity = 0.6;

  /// Helper to get hover background brightness
  static Color getHoverColor(Color baseColor) {
    // Lighten by 3% for hover state
    return baseColor.withValues(
      alpha: baseColor.alpha * 0.97,
    );
  }

  /// Helper to get pressed background brightness
  static Color getPressedColor(Color baseColor) {
    // Darken by 10% for pressed state
    return baseColor.withValues(
      alpha: baseColor.alpha * 0.90,
    );
  }

  /// Get focus ring decoration
  static BoxDecoration focusRingDecoration(Color primaryColor) {
    return BoxDecoration(
      border: Border.all(
        color: primaryColor.withValues(alpha: focusRingOpacity),
        width: focusRingWidth,
      ),
      borderRadius: BorderRadius.zero,
    );
  }

  /// Animation curve for cubic bezier-like effect
  static const Curve customCubicBezier = Cubic(0.4, 0.0, 0.2, 1.0);
}
