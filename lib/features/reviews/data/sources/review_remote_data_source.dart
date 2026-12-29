import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:plotline_mobile/core/configs/api/api_endpoints.dart';
import 'package:plotline_mobile/core/network/api_client.dart';
import 'package:plotline_mobile/features/reviews/data/models/review_comments_model.dart';
import 'package:plotline_mobile/features/reviews/data/models/review_model.dart';
import 'package:plotline_mobile/features/reviews/data/models/share_review_model.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/share_review_entity.dart';

abstract class ReviewRemoteDataSource {
  Future<Either<String, List<ReviewModel>>> getMyReviews();

  Future<Either<String, List<ReviewModel>>> getUserReviews(String userId);

  Future<Either<String, List<ReviewModel>>> getFeedReviews();

  Future<Either<String, List<ReviewModel>>> getMovieReviews(String movieId);

  Future<Either<String, Unit>> toggleReviewLike(String reviewId);

  Future<Either<String, Unit>> addReview(String movieId, String reviewText);

  Future<Either<String, Unit>> editReview(String movieId, String reviewText);

  Future<Either<String, Unit>> deleteReview(String movieId);

  Future<Either<String, ShareReviewEntity>> shareReview(String reviewId);

  Future<Either<String, List<ReviewCommentsModel>>> getAllReviewComments(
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

class ReviewRemoteDataSourceImpl implements ReviewRemoteDataSource {
  final ApiClient apiClient;

  ReviewRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<String, List<ReviewModel>>> getMyReviews() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.myReviews);

      if (response.statusCode == 200) {
        final reviews = response.data['reviews'] as List<dynamic>;

        debugPrint('Response type: ${response.data.runtimeType}');
        debugPrint('Response data: ${response.data}');

        return Right(
          reviews
              .map(
                (review) => ReviewModel.fromJson(
                  Map<String, dynamic>.from(review as Map),
                ),
              )
              .toList(),
        );
      }

      return Left('Failed to fetch reviews');
    } catch (error) {
      return Left(error.toString());
    }
  }

  @override
  Future<Either<String, List<ReviewModel>>> getUserReviews(
    String userId,
  ) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.userReviews(userId),
      );

      if (response.statusCode == 200) {
        final reviews = response.data['reviews'] as List<dynamic>;

        debugPrint('Response type: ${response.data.runtimeType}');
        debugPrint('Response data: ${response.data}');

        return Right(
          reviews
              .map(
                (review) => ReviewModel.fromJson(
                  Map<String, dynamic>.from(review as Map),
                ),
              )
              .toList(),
        );
      }

      return Left('Failed to fetch reviews');
    } catch (error) {
      return Left(error.toString());
    }
  }

  @override
  Future<Either<String, List<ReviewModel>>> getFeedReviews() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.feedReviews);

      if (response.statusCode == 200) {
        final reviews = response.data['feed'] as List<dynamic>;

        return Right(
          reviews
              .map(
                (review) => ReviewModel.fromJson(
                  Map<String, dynamic>.from(review as Map),
                ),
              )
              .toList(),
        );
      }

      return Left('Failed to fetch reviews');
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<ReviewModel>>> getMovieReviews(
    String movieId,
  ) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.movieReviews(movieId),
      );

      if (response.statusCode == 200) {
        final reviews = response.data['movieReviews'] as List<dynamic>;

        return Right(
          reviews
              .map(
                (review) => ReviewModel.fromJson(
                  Map<String, dynamic>.from(review as Map),
                ),
              )
              .toList(),
        );
      }

      return Left('Failed to fetch reviews');
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> toggleReviewLike(String reviewId) async {
    try {
      final response = await apiClient.dio.patch(
        ApiEndpoints.toggleLikeReview(reviewId),
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left("Like review failed.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> addReview(
    String movieId,
    String reviewText,
  ) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.addReview(movieId),
        data: {"review": reviewText},
      );

      if (response.statusCode == 201) {
        return const Right(unit);
      }

      return Left(response.data['error'] as String? ?? "Failed to add review");
    } on DioException catch (e) {
      final errorMessage = e.response?.data?['error'] as String?;

      return Left(errorMessage ?? "Failed to add review");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> editReview(
    String movieId,
    String reviewText,
  ) async {
    try {
      final response = await apiClient.dio.patch(
        ApiEndpoints.editReview(movieId),
        data: {"review": reviewText},
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left("Failed to update review");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> deleteReview(String movieId) async {
    try {
      final response = await apiClient.dio.delete(
        ApiEndpoints.deleteReview(movieId),
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left("Failed to delete review");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, ShareReviewEntity>> shareReview(String reviewId) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.shareReview(reviewId),
        options: Options(responseType: ResponseType.bytes),
      );

      if (response.statusCode == 200) {
        final shareReview = ShareReviewModel.fromResponse(
          image: Uint8List.fromList(response.data),
          reviewToLink: response.headers.value('x-review-link') ?? '',
        );

        return Right(shareReview);
      }

      return Left("Error sharing the review");
    } on DioException catch (e) {
      final errorMessage = e.response?.data is Map
          ? e.response?.data['error'] as String?
          : null;

      return Left(errorMessage ?? "Failed to share review");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<ReviewCommentsModel>>> getAllReviewComments(
    String reviewId,
  ) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.getAllReviewComments(reviewId),
      );

      if (response.statusCode == 200) {
        final comments = response.data['comments'] as List<dynamic>;

        return Right(
          comments
              .map(
                (comment) => ReviewCommentsModel.fromJson(
                  Map<String, dynamic>.from(comment as Map),
                ),
              )
              .toList(),
        );
      }

      return Left("Failed to fetch comments");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> addReviewComment(
    String reviewId,
    String commentText,
  ) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.addReviewComment(reviewId),
        data: {"comment": commentText},
      );

      if (response.statusCode == 201) {
        return Right(unit);
      }

      return Left("Failed to add the comment.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> editReviewComment(
    String reviewId,
    String commentId,
    String commentText,
  ) async {
    try {
      final response = await apiClient.dio.patch(
        ApiEndpoints.editReviewComment(reviewId, commentId),
        data: {"comment": commentText},
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left("Failed to update the comment.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> deleteReviewComment(
    String reviewId,
    String commentId,
  ) async {
    try {
      final response = await apiClient.dio.delete(
        ApiEndpoints.deleteReviewComment(reviewId, commentId),
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left("Failed to delete comment.");
    } catch (e) {
      return Left(e.toString());
    }
  }
}
