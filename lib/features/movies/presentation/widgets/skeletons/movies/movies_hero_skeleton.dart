import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/core/configs/theme/app_colors.dart';

class MoviesHeroSkeleton extends StatelessWidget {
  const MoviesHeroSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final backgroundColor = isDark
        ? AppColors.darkBackground
        : AppColors.lightBackground;

    final skeletonColor = context.theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.09 : 0.07,
    );

    final screenHeight = MediaQuery.sizeOf(context).height;
    final screenWidth = MediaQuery.sizeOf(context).width;

    final heroHeight = screenHeight * 0.4;

    return SizedBox(
      width: double.infinity,
      height: heroHeight,
      child: Stack(
        children: [
          // Backdrop placeholder
          Positioned.fill(child: Container(color: skeletonColor)),

          // Bottom gradient
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.transparent,
                    backgroundColor.withValues(alpha: 0.65),
                    backgroundColor,
                  ],
                ),
              ),
            ),
          ),

          // Hero content placeholders
          Positioned(
            left: 16,
            right: 16,
            bottom: 16,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Trending pill
                _SkeletonBox(
                  width: 105,
                  height: 27,
                  color: skeletonColor,
                  radius: 50,
                ),

                const SizedBox(height: 8),

                // Movie title
                _SkeletonBox(
                  width: screenWidth * 0.7,
                  height: 25,
                  color: skeletonColor,
                ),

                const SizedBox(height: 7),

                _SkeletonBox(
                  width: screenWidth * 0.45,
                  height: 25,
                  color: skeletonColor,
                ),

                const SizedBox(height: 12),

                // Movie metadata
                Row(
                  children: [
                    _SkeletonBox(width: 45, height: 15, color: skeletonColor),
                    const SizedBox(width: 14),
                    _SkeletonBox(width: 55, height: 15, color: skeletonColor),
                    const SizedBox(width: 14),
                    _SkeletonBox(width: 40, height: 15, color: skeletonColor),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SkeletonBox extends StatelessWidget {
  final double width;
  final double height;
  final double radius;
  final Color color;

  const _SkeletonBox({
    required this.width,
    required this.height,
    required this.color,
    this.radius = 6,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }
}
