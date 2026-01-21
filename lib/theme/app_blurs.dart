import 'dart:ui';
import 'package:flutter/material.dart';

/// Glassmorphic blur effects for premium, modern UI
/// Uses BackdropFilter with ImageFilter.blur() for frosted glass effect
class AppBlurs {
  /// Background blur for modals/overlays (20-40 sigma)
  /// Typically used for modal dialogs and overlay backgrounds
  static const double modalBlurSigma = 30;

  /// Navigation blur (10-15 sigma)
  /// Typically used for sidebar/header blurs
  static const double navigationBlurSigma = 12;

  /// Overlay blur for translucent surfaces
  static const double overlayBlurSigma = 25;

  /// Subtle blur for hover states
  static const double subtleBlurSigma = 8;

  /// Get modal blur effect - heavy blur for backgrounds
  static BackdropFilter getModalBlur({Widget? child}) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: modalBlurSigma, sigmaY: modalBlurSigma),
      child: child ?? const SizedBox.expand(),
    );
  }

  /// Get navigation blur effect - subtle blur for bars
  static BackdropFilter getNavigationBlur({Widget? child}) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: navigationBlurSigma, sigmaY: navigationBlurSigma),
      child: child ?? const SizedBox.expand(),
    );
  }

  /// Get overlay blur effect - medium blur for overlays
  static BackdropFilter getOverlayBlur({Widget? child}) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: overlayBlurSigma, sigmaY: overlayBlurSigma),
      child: child ?? const SizedBox.expand(),
    );
  }

  /// Get subtle blur effect - very light blur
  static BackdropFilter getSubtleBlur({Widget? child}) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: subtleBlurSigma, sigmaY: subtleBlurSigma),
      child: child ?? const SizedBox.expand(),
    );
  }

  /// Custom blur with specific sigma value
  static BackdropFilter customBlur(double sigma, {Widget? child}) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: sigma, sigmaY: sigma),
      child: child ?? const SizedBox.expand(),
    );
  }

  /// Wrapped modal blur container
  static Widget modalBlurContainer({
    required Widget child,
    Color backgroundColor = const Color(0x80000000),
  }) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: modalBlurSigma, sigmaY: modalBlurSigma),
      child: Container(
        color: backgroundColor,
        child: child,
      ),
    );
  }

  /// Wrapped navigation blur container
  static Widget navigationBlurContainer({
    required Widget child,
    Color backgroundColor = const Color(0xF2FFFFFF),
  }) {
    return BackdropFilter(
      filter: ImageFilter.blur(sigmaX: navigationBlurSigma, sigmaY: navigationBlurSigma),
      child: Container(
        color: backgroundColor,
        child: child,
      ),
    );
  }
}
