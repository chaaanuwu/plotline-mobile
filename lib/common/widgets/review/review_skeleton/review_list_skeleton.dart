import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/widgets/review/review_skeleton/review_item_skeleton.dart';

class ReviewListSkeleton extends StatelessWidget {
  final int itemCount;

  const ReviewListSkeleton({super.key, this.itemCount = 3});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: List.generate(
          itemCount,
          (index) => const Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: ReviewItemSkeleton(),
          ),
        ),
      ),
    );
  }
}
