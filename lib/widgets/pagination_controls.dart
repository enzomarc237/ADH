import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

/// Pagination controls widget matching the reference design
/// Shows "Page X of Y" with numbered page buttons
class PaginationControls extends StatelessWidget {
  final int currentPage;
  final int totalPages;
  final Function(int)? onPageChanged;

  const PaginationControls({
    super.key,
    required this.currentPage,
    required this.totalPages,
    this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    if (totalPages <= 1) {
      return const SizedBox.shrink();
    }

    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: AppTheme.spacingMd,
        horizontal: AppTheme.spacingLg,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Page info text
          Text(
            'Page $currentPage of $totalPages',
            style: AppTheme.bodyMedium(context),
          ),
          const SizedBox(width: AppTheme.spacingXl),
          // Navigation controls
          _buildNavigationControls(context),
        ],
      ),
    );
  }

  Widget _buildNavigationControls(BuildContext context) {
    final List<Widget> pageButtons = [];

    // Previous arrow
    pageButtons.add(
      _NavArrowButton(
        icon: CupertinoIcons.chevron_left,
        isEnabled: currentPage > 1,
        onPressed: () => onPageChanged?.call(currentPage - 1),
      ),
    );

    pageButtons.add(const SizedBox(width: AppTheme.spacingSm));

    // Page number buttons
    final visiblePages = _getVisiblePageNumbers();
    for (int i = 0; i < visiblePages.length; i++) {
      final pageNum = visiblePages[i];

      if (pageNum == -1) {
        // Ellipsis
        pageButtons.add(
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Text('...', style: AppTheme.bodyMedium(context)),
          ),
        );
      } else {
        pageButtons.add(
          _PageButton(
            pageNumber: pageNum,
            isSelected: pageNum == currentPage,
            onPressed: () => onPageChanged?.call(pageNum),
          ),
        );
      }

      if (i < visiblePages.length - 1) {
        pageButtons.add(const SizedBox(width: 4));
      }
    }

    pageButtons.add(const SizedBox(width: AppTheme.spacingSm));

    // Next arrow
    pageButtons.add(
      _NavArrowButton(
        icon: CupertinoIcons.chevron_right,
        isEnabled: currentPage < totalPages,
        onPressed: () => onPageChanged?.call(currentPage + 1),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: pageButtons,
    );
  }

  /// Get visible page numbers with ellipsis (-1) for gaps
  List<int> _getVisiblePageNumbers() {
    const maxVisible = 7;

    if (totalPages <= maxVisible) {
      return List.generate(totalPages, (i) => i + 1);
    }

    final List<int> pages = [];

    // Always show first page
    pages.add(1);

    if (currentPage > 3) {
      pages.add(-1); // Ellipsis
    }

    // Show pages around current
    for (int i = currentPage - 1; i <= currentPage + 1; i++) {
      if (i > 1 && i < totalPages) {
        pages.add(i);
      }
    }

    if (currentPage < totalPages - 2) {
      pages.add(-1); // Ellipsis
    }

    // Always show last page
    pages.add(totalPages);

    return pages;
  }
}

/// Navigation arrow button (previous/next)
class _NavArrowButton extends StatefulWidget {
  final IconData icon;
  final bool isEnabled;
  final VoidCallback? onPressed;

  const _NavArrowButton({
    required this.icon,
    required this.isEnabled,
    this.onPressed,
  });

  @override
  State<_NavArrowButton> createState() => _NavArrowButtonState();
}

class _NavArrowButtonState extends State<_NavArrowButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.isEnabled ? widget.onPressed : null,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: widget.isEnabled && _isHovering
                ? AppTheme.of(context).baseBackground
                : const Color(0x00000000),
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            border: Border.all(
              color: widget.isEnabled
                  ? AppTheme.of(context).borderLight
                  : AppTheme.of(context).borderLight.withValues(alpha: 0.5),
            ),
          ),
          child: Icon(
            widget.icon,
            size: 14,
            color: widget.isEnabled
                ? AppTheme.of(context).textSecondary
                : AppTheme.of(context).textTertiary,
          ),
        ),
      ),
    );
  }
}

/// Page number button
class _PageButton extends StatefulWidget {
  final int pageNumber;
  final bool isSelected;
  final VoidCallback? onPressed;

  const _PageButton({
    required this.pageNumber,
    required this.isSelected,
    this.onPressed,
  });

  @override
  State<_PageButton> createState() => _PageButtonState();
}

class _PageButtonState extends State<_PageButton> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onPressed,
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: widget.isSelected
                ? AppTheme.of(context).primaryAccent
                : _isHovering
                    ? AppTheme.of(context).baseBackground
                    : const Color(0x00000000),
            borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
            border: widget.isSelected
                ? null
                : Border.all(color: AppTheme.of(context).borderLight),
          ),
          child: Center(
            child: Text(
              widget.pageNumber.toString(),
              style: TextStyle(
                fontSize: 13,
                fontWeight:
                    widget.isSelected ? FontWeight.w600 : FontWeight.w400,
                color: widget.isSelected
                    ? CupertinoColors.white
                    : AppTheme.of(context).textSecondary,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
