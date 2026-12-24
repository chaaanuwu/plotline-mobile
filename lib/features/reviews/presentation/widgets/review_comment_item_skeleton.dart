import 'package:flutter/material.dart';

class ReviewCommentItemSkeleton extends StatefulWidget {
  final Color subtitleColor;
  final Color cardColor;

  const ReviewCommentItemSkeleton({
    super.key,
    required this.subtitleColor,
    required this.cardColor,
  });

  @override
  State<ReviewCommentItemSkeleton> createState() =>
      _ReviewCommentItemSkeletonState();
}

class _ReviewCommentItemSkeletonState extends State<ReviewCommentItemSkeleton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
      lowerBound: 0.3,
      upperBound: 0.7,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Widget _placeholder({
    required double width,
    required double height,
    double radius = 6,
  }) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(opacity: _controller.value, child: child);
      },
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          color: widget.subtitleColor.withValues(alpha: 0.25),
          borderRadius: BorderRadius.circular(radius),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Avatar
        Container(
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: widget.cardColor,
            shape: BoxShape.circle,
          ),
          child: Center(child: _placeholder(width: 38, height: 38, radius: 50)),
        ),
        const SizedBox(width: 12),

        // Comment content
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 13,
                ),
                decoration: BoxDecoration(
                  color: widget.cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _placeholder(width: 105, height: 11),
                    const SizedBox(height: 10),
                    _placeholder(width: double.infinity, height: 10),
                    const SizedBox(height: 7),
                    _placeholder(width: 180, height: 10),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              _placeholder(width: 35, height: 9),
            ],
          ),
        ),
      ],
    );
  }
}
