import 'package:flutter/cupertino.dart';
import '../theme/app_theme.dart';

/// User profile widget for sidebar bottom
/// Shows avatar, name, and organization with options menu
class UserProfileWidget extends StatefulWidget {
  final String userName;
  final String? organizationName;
  final String? avatarUrl;
  final VoidCallback? onTap;
  final VoidCallback? onOptionsPressed;

  const UserProfileWidget({
    super.key,
    required this.userName,
    this.organizationName,
    this.avatarUrl,
    this.onTap,
    this.onOptionsPressed,
  });

  @override
  State<UserProfileWidget> createState() => _UserProfileWidgetState();
}

class _UserProfileWidgetState extends State<UserProfileWidget> {
  bool _isHovering = false;

  @override
  Widget build(BuildContext context) {
    final initials = _getInitials(widget.userName);

    return MouseRegion(
      onEnter: (_) => setState(() => _isHovering = true),
      onExit: (_) => setState(() => _isHovering = false),
      child: GestureDetector(
        onTap: widget.onTap,
        child: Container(
          margin: const EdgeInsets.all(AppTheme.spacingMd),
          padding: const EdgeInsets.all(AppTheme.spacingMd),
          decoration: BoxDecoration(
            color: _isHovering
                ? AppTheme.of(context).baseBackground
                : const Color(0x00000000),
            borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
          ),
          child: Row(
            children: [
              // Avatar
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: AppTheme.of(context).primaryAccent,
                  borderRadius: BorderRadius.circular(AppTheme.radiusMedium),
                ),
                child: Center(
                  child: Text(
                    initials,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: CupertinoColors.white,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: AppTheme.spacingSm),
              // Name and org
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      widget.userName,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: AppTheme.of(context).textPrimary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (widget.organizationName != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        widget.organizationName!,
                        style: AppTheme.bodySmall(context),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ],
                ),
              ),
              // Options menu
              if (widget.onOptionsPressed != null)
                GestureDetector(
                  onTap: widget.onOptionsPressed,
                  child: Icon(
                    CupertinoIcons.ellipsis,
                    size: 18,
                    color: AppTheme.of(context).textTertiary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    } else if (parts.isNotEmpty && parts[0].isNotEmpty) {
      return parts[0][0].toUpperCase();
    }
    return '?';
  }
}
