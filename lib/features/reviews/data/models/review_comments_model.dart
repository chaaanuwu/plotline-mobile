import 'package:plotline_mobile/features/reviews/data/models/review_user_model.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';

class ReviewCommentsModel extends ReviewCommentsEntity {
  ReviewCommentsModel({
    required super.commentId,
    required super.reviewId,
    required super.userEntity,
    required super.comment,
    required super.createdAt,
  });

  factory ReviewCommentsModel.fromJson(Map<String, dynamic> json) {
    return ReviewCommentsModel(
      commentId: json['_id'],
      reviewId: json['reviewId'],
      userEntity: ReviewUserModel.fromJson(
        Map<String, dynamic>.from(json['userId']),
      ),
      comment: json['comment'],
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}
