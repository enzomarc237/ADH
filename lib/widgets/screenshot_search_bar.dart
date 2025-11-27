import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macos_ui/macos_ui.dart';
import '../providers/screenshot_providers.dart';
import '../providers/focus_providers.dart';

class ScreenshotSearchBar extends ConsumerWidget {
  final VoidCallback onSearchChanged;

  const ScreenshotSearchBar({
    super.key,
    required this.onSearchChanged,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final searchQuery = ref.watch(searchQueryProvider);
    final focusNode = ref.watch(searchFocusNodeProvider);

    return Container(
      decoration: BoxDecoration(
        color: CupertinoColors.systemBackground,
        border: const Border(
          bottom: BorderSide(
            color: CupertinoColors.systemGrey5,
            width: 0.5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: MacosSearchField(
                focusNode: focusNode,
                placeholder: 'Search screenshots by title or description',
                onChanged: (value) {
                  ref.read(searchQueryProvider.notifier).state = value;
                  onSearchChanged();
                },
              ),
            ),
            const SizedBox(width: 12),
            // Clear filters button
            if (searchQuery.isNotEmpty ||
                ref.watch(selectedTagsProvider).isNotEmpty ||
                ref.watch(showFavoritesOnlyProvider))
              CupertinoButton(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Text(
                  'Clear',
                  style: TextStyle(
                    color: CupertinoColors.systemBlue,
                    fontSize: 13,
                  ),
                ),
                onPressed: () {
                  ref.read(searchQueryProvider.notifier).state = '';
                  ref.read(selectedTagsProvider.notifier).state = [];
                  ref.read(showFavoritesOnlyProvider.notifier).state = false;
                  onSearchChanged();
                },
              ),
          ],
        ),
      ),
    );
  }
}
