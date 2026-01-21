import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

/// Skeleton screen with pulse animation for loading states
/// Provides visual feedback while content loads
class AppSkeletonLoader extends StatefulWidget {
  final int itemCount;
  final Axis direction;
  final double height;
  final double width;

  const AppSkeletonLoader({
    Key? key,
    this.itemCount = 3,
    this.direction = Axis.vertical,
    this.height = 120,
    this.width = double.infinity,
  }) : super(key: key);

  @override
  State<AppSkeletonLoader> createState() => _AppSkeletonLoaderState();
}

class _AppSkeletonLoaderState extends State<AppSkeletonLoader>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _shimmerAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
    _shimmerAnimation = Tween<double>(begin: -1.0, end: 2.0)
        .animate(CurvedAnimation(parent: _animationController, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = AppTheme.of(context);

    return ListView.builder(
      scrollDirection: widget.direction,
      itemCount: widget.itemCount,
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.all(AppTheme.spacingMd),
          child: _SkeletonCard(
            height: widget.height,
            width: widget.width,
            shimmerAnimation: _shimmerAnimation,
            baseColor: colors.cardLayerOne,
            highlightColor: colors.elevatedLayerTwo,
          ),
        );
      },
    );
  }
}

class _SkeletonCard extends StatelessWidget {
  final double height;
  final double width;
  final Animation<double> shimmerAnimation;
  final Color baseColor;
  final Color highlightColor;

  const _SkeletonCard({
    required this.height,
    required this.width,
    required this.shimmerAnimation,
    required this.baseColor,
    required this.highlightColor,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: shimmerAnimation,
      builder: (context, child) {
        return Container(
          height: height,
          width: width,
          decoration: BoxDecoration(
            color: baseColor,
            borderRadius: BorderRadius.circular(AppTheme.radiusLarge),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.05),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Stack(
            children: [
              // Placeholder bars
              Padding(
                padding: EdgeInsets.all(AppTheme.spacingMd),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Image placeholder
                    Container(
                      height: height * 0.5,
                      width: width * 0.8,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      ),
                    ),
                    // Title placeholder
                    Container(
                      height: 12,
                      width: width * 0.6,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      ),
                    ),
                    // Subtitle placeholder
                    Container(
                      height: 10,
                      width: width * 0.4,
                      decoration: BoxDecoration(
                        color: highlightColor,
                        borderRadius: BorderRadius.circular(AppTheme.radiusSmall),
                      ),
                    ),
                  ],
                ),
              ),
              // Shimmer overlay
              Positioned.fill(
                child: Transform.translate(
                  offset: Offset(shimmerAnimation.value * width, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.transparent,
                          Colors.white.withValues(alpha: 0.1),
                          Colors.transparent,
                        ],
                        stops: const [0.0, 0.5, 1.0],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
