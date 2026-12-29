import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/features/reviews/data/sources/review_remote_data_source.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/share_review_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class ReviewRepositoryImpl implements ReviewRepository {
  final ReviewRemoteDataSource remoteDataSource;

  ReviewRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, List<ReviewEntity>>> getMyReviews() async {
    final result = await remoteDataSource.getMyReviews();

    return result.fold(
      (error) async => Left<String, List<ReviewEntity>>(error),
      (reviews) async => Right<String, List<ReviewEntity>>(reviews),
    );
  }

  @override
  Future<Either<String, List<ReviewEntity>>> getUserReviews(
    String userId,
  ) async {
    final result = await remoteDataSource.getUserReviews(userId);

    return result.fold(
      (error) async => Left<String, List<ReviewEntity>>(error),
      (reviews) async => Right<String, List<ReviewEntity>>(reviews),
    );
  }

  @override
  Future<Either<String, List<ReviewEntity>>> getFeedReviews() async {
    final result = await remoteDataSource.getFeedReviews();

    return result.fold(
      (error) async => Left<String, List<ReviewEntity>>(error),
      (reviews) async => Right<String, List<ReviewEntity>>(reviews),
    );
  }

  @override
  Future<Either<String, List<ReviewEntity>>> getMovieReviews(
    String movieId,
  ) async {
    final result = await remoteDataSource.getMovieReviews(movieId);

    return result.fold(
      (error) async => Left<String, List<ReviewEntity>>(error),
      (reviews) async => Right<String, List<ReviewEntity>>(reviews),
    );
  }

  @override
  Future<Either<String, Unit>> toggleReviewLike(String reviewId) async {
    final result = await remoteDataSource.toggleReviewLike(reviewId);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, Unit>> addReview(
    String movieId,
    String reviewText,
  ) async {
    final result = await remoteDataSource.addReview(movieId, reviewText);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, Unit>> editReview(
    String movieId,
    String reviewText,
  ) async {
    final result = await remoteDataSource.editReview(movieId, reviewText);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, Unit>> deleteReview(String movieId) async {
    final result = await remoteDataSource.deleteReview(movieId);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, List<ReviewCommentsEntity>>> getAllReviewComments(
    String reviewId,
  ) async {
    final result = await remoteDataSource.getAllReviewComments(reviewId);

    return result.fold(
      (error) async => Left<String, List<ReviewCommentsEntity>>(error),
      (result) async => Right<String, List<ReviewCommentsEntity>>(result),
    );
  }

  @override
  Future<Either<String, Unit>> addReviewComment(
    String reviewId,
    String commentText,
  ) async {
    final result = await remoteDataSource.addReviewComment(
      reviewId,
      commentText,
    );

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, Unit>> editReviewComment(
    String reviewId,
    String commentId,
    String commentText,
  ) async {
    final result = await remoteDataSource.editReviewComment(
      reviewId,
      commentId,
      commentText,
    );

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, Unit>> deleteReviewComment(
    String reviewId,
    String commentId,
  ) async {
    final result = await remoteDataSource.deleteReviewComment(
      reviewId,
      commentId,
    );

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }

  @override
  Future<Either<String, ShareReviewEntity>> shareReview(String reviewId) async {
    final result = await remoteDataSource.shareReview(reviewId);

    return result.fold(
      (error) async => Left<String, ShareReviewEntity>(error),
      (result) async => Right<String, ShareReviewEntity>(result),
    );
  }
}
