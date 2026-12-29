import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/share_review_entity.dart';

abstract class ReviewRepository {
  Future<Either<String, List<ReviewEntity>>> getMyReviews();

  Future<Either<String, List<ReviewEntity>>> getUserReviews(String userId);

  Future<Either<String, List<ReviewEntity>>> getFeedReviews();

  Future<Either<String, List<ReviewEntity>>> getMovieReviews(String movieId);

  Future<Either<String, Unit>> toggleReviewLike(String reviewId);

  Future<Either<String, Unit>> addReview(String movieId, String reviewText);

  Future<Either<String, Unit>> editReview(String movieId, String reviewText);

  Future<Either<String, Unit>> deleteReview(String movieId);

  Future<Either<String, ShareReviewEntity>> shareReview(String reviewId);

  Future<Either<String, List<ReviewCommentsEntity>>> getAllReviewComments(
    String reviewId,
  );

  Future<Either<String, Unit>> addReviewComment(
    String reviewId,
    String commentText,
  );

  Future<Either<String, Unit>> editReviewComment(
    String reviewId,
    String commentId,
    String commentText,
  );

  Future<Either<String, Unit>> deleteReviewComment(
    String reviewId,
    String commentId,
  );
}
