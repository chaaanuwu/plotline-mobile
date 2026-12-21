import 'package:flutter/material.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/presentation/widgets/review_comment_avatar.dart';

class ReviewCommentItem extends StatelessWidget {
  final ReviewCommentsEntity comment;
  final Color textColor;
  final Color subtitleColor;
  final Color cardColor;

  const ReviewCommentItem({
    super.key,
    required this.comment,
    required this.textColor,
    required this.subtitleColor,
    required this.cardColor,
  });

  String _formatTime(String dateString) {
    final date = DateTime.tryParse(dateString)?.toLocal();

    if (date == null) return '';

    final difference = DateTime.now().difference(date);

    if (difference.isNegative || difference.inSeconds < 60) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours}h';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays}d';
    }

    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final user = comment.userEntity;
    final fullName = '${user.firstName} ${user.lastName}'.trim();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ReviewCommentAvatar(
          userId: user.userId,
          imageUrl: user.avatar,
          name: fullName,
          backgroundColor: cardColor,
          textColor: textColor,
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 11,
                ),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      fullName.isEmpty ? 'Unknown User' : fullName,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      comment.comment,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _formatTime(comment.createdAt.toString()),
                style: TextStyle(color: subtitleColor, fontSize: 11),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
