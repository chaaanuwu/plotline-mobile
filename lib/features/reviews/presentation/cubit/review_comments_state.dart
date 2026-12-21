import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';

abstract class ReviewCommentsState {}

class ReviewCommentsInitial extends ReviewCommentsState {}

class ReviewCommentsLoading extends ReviewCommentsState {}

class ReviewCommentsLoaded extends ReviewCommentsState {
  final List<ReviewCommentsEntity> reviewComments;

  ReviewCommentsLoaded({required this.reviewComments});
}

class ReviewCommentsError extends ReviewCommentsState {}
