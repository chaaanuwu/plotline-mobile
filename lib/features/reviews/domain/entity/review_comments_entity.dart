import 'package:plotline_mobile/features/reviews/domain/entity/review_user_entity.dart';

class ReviewCommentsEntity {
  final String commentId;
  final String reviewId;
  final ReviewUserEntity userEntity;
  final String comment;
  final DateTime createdAt;

  ReviewCommentsEntity({
    required this.commentId,
    required this.reviewId,
    required this.userEntity,
    required this.comment,
    required this.createdAt,
  });
}
