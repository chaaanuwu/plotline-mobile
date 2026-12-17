import 'package:plotline_mobile/features/reviews/domain/entity/review_entity.dart';

abstract class ReviewState {}

class ReviewInitial extends ReviewState {}

class ReviewLoading extends ReviewState {}

class ReviewLoaded extends ReviewState {
  final List<ReviewEntity> reviews;

  ReviewLoaded(this.reviews);
}

class ReviewLikeLoading extends ReviewState {
  final String reviewId;

  ReviewLikeLoading(this.reviewId);
}

class ReviewLikeSuccess extends ReviewState {
  final List<ReviewEntity> reviews;

  ReviewLikeSuccess(this.reviews);
}

class ReviewAdded extends ReviewState {}

class ReviewError extends ReviewState {
  final String message;

  ReviewError(this.message);
}
