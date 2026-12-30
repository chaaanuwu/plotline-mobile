import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';

class ReviewItemSkeleton extends StatefulWidget {
  const ReviewItemSkeleton({super.key});

  @override
  State<ReviewItemSkeleton> createState() => _ReviewItemSkeletonState();
}

class _ReviewItemSkeletonState extends State<ReviewItemSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;

    final baseColor = isDark
        ? const Color(0xFF242424)
        : const Color(0xFFE9E9E9);

    final highlightColor = isDark
        ? const Color(0xFF353535)
        : const Color(0xFFF5F5F5);

    final cardColor = isDark ? const Color(0xFF151515) : Colors.white;

    final borderColor = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : Colors.black.withValues(alpha: 0.07);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: borderColor),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return ShaderMask(
                blendMode: BlendMode.srcATop,
                shaderCallback: (bounds) {
                  final value = _controller.value * 2 - 1;
      
                  return LinearGradient(
                    begin: Alignment(value - 1, 0),
                    end: Alignment(value + 1, 0),
                    colors: [baseColor, highlightColor, baseColor],
                    stops: const [0.35, 0.5, 0.65],
                  ).createShader(bounds);
                },
                child: child,
              );
            },
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Reviewer header
                _buildHeader(baseColor),
      
                // Movie preview
                _buildMoviePreview(baseColor),
      
                // Review description
                _buildReviewContent(baseColor),
      
                // Social actions
                _buildSocialActions(baseColor, borderColor),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(Color baseColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
      child: Row(
        children: [
          _circle(baseColor, 46),

          const SizedBox(width: 11),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _box(baseColor, width: 125, height: 12),
                const SizedBox(height: 8),
                _box(baseColor, width: 75, height: 9),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMoviePreview(Color baseColor) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(17),
        child: Container(
          height: 168,
          width: double.infinity,
          color: baseColor,
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              // Poster placeholder
              Container(
                width: 91,
                height: 140,
                decoration: BoxDecoration(
                  color: Colors.black.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(9),
                ),
              ),

              const SizedBox(width: 15),

              // Movie details
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _box(
                      Colors.white.withValues(alpha: 0.35),
                      width: 95,
                      height: 10,
                    ),

                    const SizedBox(height: 12),

                    _box(
                      Colors.white.withValues(alpha: 0.55),
                      width: double.infinity,
                      height: 14,
                    ),

                    const SizedBox(height: 8),

                    _box(
                      Colors.white.withValues(alpha: 0.4),
                      width: 105,
                      height: 14,
                    ),

                    const SizedBox(height: 11),

                    _buildGenrePlaceholders(),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGenrePlaceholders() {
    return Wrap(
      spacing: 5,
      runSpacing: 6,
      children: [
        _box(
          Colors.white.withValues(alpha: 0.3),
          width: 43,
          height: 19,
          radius: 6,
        ),
        _box(
          Colors.white.withValues(alpha: 0.3),
          width: 52,
          height: 19,
          radius: 6,
        ),
        _box(
          Colors.white.withValues(alpha: 0.3),
          width: 39,
          height: 19,
          radius: 6,
        ),
      ],
    );
  }

  Widget _buildReviewContent(Color baseColor) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(17, 21, 17, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _box(baseColor, width: double.infinity, height: 11),
          const SizedBox(height: 11),
          _box(baseColor, width: double.infinity, height: 11),
          const SizedBox(height: 11),
          _box(baseColor, width: double.infinity, height: 11),
          const SizedBox(height: 11),
          _box(baseColor, width: 190, height: 11),
        ],
      ),
    );
  }

  Widget _buildSocialActions(Color baseColor, Color borderColor) {
    return Column(
      children: [
        Divider(height: 1, thickness: 1, color: borderColor),

        Padding(
          padding: const EdgeInsets.fromLTRB(10, 14, 10, 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildActionPlaceholder(baseColor),
              _buildActionPlaceholder(baseColor),
              _buildActionPlaceholder(baseColor),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildActionPlaceholder(Color baseColor) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _circle(baseColor, 17),
        const SizedBox(width: 8),
        _box(baseColor, width: 38, height: 10),
      ],
    );
  }

  Widget _box(
    Color color, {
    required double width,
    required double height,
    double radius = 5,
  }) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
      ),
    );
  }

  Widget _circle(Color color, double size) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
  }
}
