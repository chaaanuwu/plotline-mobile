import 'package:flutter/material.dart';
import 'package:plotline_mobile/common/helpers/is_dark_mode.dart';
import 'package:plotline_mobile/common/widgets/button/basic_app_button.dart';

class RatingSheet extends StatefulWidget {
  const RatingSheet({super.key});

  static Future<int?> show(BuildContext context) {
    return showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RatingSheet(),
    );
  }

  @override
  State<RatingSheet> createState() => _RatingSheetState();
}

class _RatingSheetState extends State<RatingSheet> {
  int? selectedRating;

  @override
  Widget build(BuildContext context) {
    final accentColor = context.theme.colorScheme.primary;

    return Container(
      padding: EdgeInsets.only(
        left: 24,
        right: 24,
        top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 32,
      ),
      decoration: const BoxDecoration(
        color: Color(0xFF0A0A0A),
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white24,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 28),

          const Text(
            'Rate this movie',
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),

          const Text(
            'How would you rate this movie?',
            style: TextStyle(color: Colors.white60, fontSize: 14),
          ),
          const SizedBox(height: 28),

          Wrap(
            spacing: 8,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: List.generate(10, (index) {
              final rating = index + 1;
              final isSelected =
                  selectedRating != null && rating <= selectedRating!;

              return GestureDetector(
                onTap: () {
                  setState(() {
                    selectedRating = rating;
                  });
                },
                child: AnimatedScale(
                  scale: selectedRating == rating ? 1.2 : 1.0,
                  duration: const Duration(milliseconds: 150),
                  child: Icon(
                    isSelected ? Icons.favorite : Icons.favorite_border,
                    color: isSelected
                        ? accentColor
                        : Colors.white38,
                    size: 28,
                  ),
                ),
              );
            }),
          ),

          const SizedBox(height: 20),

          Text(
            selectedRating == null
                ? 'Select your rating'
                : '$selectedRating / 10',
            style: TextStyle(
              color: accentColor,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 28),

          BasicAppButton(
            title: const Text('Submit Rating'),
            height: 64,
            backgroundColor: accentColor,
            textColor: Colors.white,
            onPressed: selectedRating == null
                ? null
                : () {
                    Navigator.pop(context, selectedRating);
                  },
          ),
        ],
      ),
    );
  }
}
