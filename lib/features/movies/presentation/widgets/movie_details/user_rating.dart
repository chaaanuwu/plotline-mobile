import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';

class UserRatingStars extends StatelessWidget {
  final double rating;

  const UserRatingStars({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(10, (index) {
        final isFilled = index < rating.round();

        return Icon(
          isFilled ? Icons.star_rounded : Icons.star_outline_rounded,
          color: isFilled
              ? context.theme.colorScheme.primary
              : context.theme.colorScheme.onSurface.withValues(alpha: 0.3),
          size: 20,
        );
      }),
    );
  }
}
