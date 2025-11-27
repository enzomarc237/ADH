import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Search field focus node provider
final searchFocusNodeProvider = Provider((ref) {
  return FocusNode();
});

/// Grid focus node provider for keyboard shortcuts
final gridFocusNodeProvider = Provider((ref) {
  return FocusNode();
});
