import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/common/widgets/movie_cover/movie_cover_card.dart';

class HistorySection extends StatelessWidget {
  final String title;
  final String cover;
  final String watchedDate;
  final double height;
  final double width;

  const HistorySection({
    super.key,
    required this.title,
    required this.cover,
    required this.watchedDate,
    required this.height,
    required this.width,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = context.isDarkMode;
    final textColor = isDark ? Colors.white : Colors.black;
    final primaryColor = context.theme.colorScheme.primary;

    return SizedBox(
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 3,
                height: 20,
                decoration: BoxDecoration(
                  color: primaryColor,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'History',
                style: TextStyle(
                  color: textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          MovieCoverCard(
            cover: cover,
            height: height,
            width: width,
            title: title,
            watchedDate: watchedDate,
          ),
        ],
      ),
    );
  }
}
