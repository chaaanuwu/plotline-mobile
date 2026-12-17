import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';

class MovieSectionSkeleton extends StatelessWidget {
  final bool showTrendingIcon;

  const MovieSectionSkeleton({super.key, this.showTrendingIcon = false});

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final skeletonColor = context.theme.colorScheme.onSurface.withValues(
      alpha: isDark ? 0.09 : 0.07,
    );

    return Padding(
      padding: showTrendingIcon
          ? const EdgeInsets.symmetric(vertical: 12.0)
          : const EdgeInsets.all(12.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Section heading
          Padding(
            padding: showTrendingIcon
                ? const EdgeInsets.symmetric(horizontal: 12.0)
                : const EdgeInsets.all(12.0),
            child: _SkeletonBox(
              width: showTrendingIcon ? 150 : 115,
              height: 27,
              color: skeletonColor,
            ),
          ),

          const SizedBox(height: 12),

          // Movie posters
          SizedBox(
            height: 200,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              itemCount: 5,
              itemBuilder: (context, index) => Container(
                margin: const EdgeInsets.symmetric(horizontal: 6),
                child: _SkeletonBox(
                  width: 130,
                  height: 195,
                  color: skeletonColor,
                  radius: 12,
                ),
              ),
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
