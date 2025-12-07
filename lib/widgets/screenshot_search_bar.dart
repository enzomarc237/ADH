import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:macos_ui/macos_ui.dart';
import '../providers/screenshot_providers.dart';
import '../providers/focus_providers.dart';
import '../theme/app_theme.dart';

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
        color: AppTheme.of(context).backgroundLight,
        border: Border(
          bottom: BorderSide(
            color: AppTheme.of(context).borderLight,
            width: 0.5,
          ),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.spacingLg),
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
            const SizedBox(width: AppTheme.spacingMd),
            // Clear filters button
            if (searchQuery.isNotEmpty ||
                ref.watch(selectedTagsProvider).isNotEmpty ||
                ref.watch(showFavoritesOnlyProvider))
              CupertinoButton(
                padding:
                    const EdgeInsets.symmetric(horizontal: AppTheme.spacingMd),
                child: Text(
                  'Clear',
                  style: TextStyle(
                    color: AppTheme.of(context).info,
                    fontSize: AppTheme.bodySmall(context).fontSize,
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
