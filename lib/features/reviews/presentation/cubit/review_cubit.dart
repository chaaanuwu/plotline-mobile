import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/foundation.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/add_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/delete_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/edit_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_community_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_feed_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_my_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_user_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/share_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/toggle_review_like_usecase.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_state.dart';

class ReviewCubit extends Cubit<ReviewState> {
  final GetMyReviewsUsecase getMyReviewsUsecase;
  final GetUserReviewsUsecase getUserReviewsUsecase;
  final GetFeedReviewsUsecase getFeedReviewsUsecase;
  final GetCommunityReviewsUsecase getCommunityReviewsUsecase;
  final ToggleReviewLikeUsecase toggleReviewLikeUsecase;
  final AddReviewUsecase addReviewUsecase;
  final EditReviewUsecase editReviewUsecase;
  final DeleteReviewUsecase deleteReviewUsecase;
  final ShareReviewUsecase shareReviewUsecase;

  ReviewCubit({
    required this.getMyReviewsUsecase,
    required this.getUserReviewsUsecase,
    required this.getFeedReviewsUsecase,
    required this.getCommunityReviewsUsecase,
    required this.addReviewUsecase,
    required this.toggleReviewLikeUsecase,
    required this.editReviewUsecase,
    required this.deleteReviewUsecase,
    required this.shareReviewUsecase,
  }) : super(ReviewInitial());

  Future<void> getMyReviews() async {
    debugPrint('Fetching my reviews...');

    emit(ReviewLoading());

    final result = await getMyReviewsUsecase(NoParams());

    result.fold(
      (failure) {
        debugPrint('Reviews API failed: $failure');
        emit(ReviewError(failure));
      },
      (reviews) {
        debugPrint('Reviews fetched: ${reviews.length}');
        debugPrint('Reviews data: $reviews');

        emit(ReviewLoaded(reviews));
      },
    );
  }

  Future<void> getUserReviews(String userId) async {
    debugPrint('Fetching user reviews for: $userId');

    emit(ReviewLoading());

    final result = await getUserReviewsUsecase(userId);

    result.fold(
      (failure) {
        debugPrint('Reviews API failed: $failure');
        emit(ReviewError(failure));
      },
      (reviews) {
        debugPrint('Reviews fetched: ${reviews.length}');
        emit(ReviewLoaded(reviews));
      },
    );
  }

  Future<void> getFeedReviews() async {
    debugPrint('Fetching feed reviews...');

    emit(ReviewLoading());

    final result = await getFeedReviewsUsecase(NoParams());

    result.fold(
      (failure) {
        debugPrint('Reviews API failed: $failure');
        emit(ReviewError(failure));
      },
      (reviews) {
        debugPrint('Reviews fetched: ${reviews.length}');
        debugPrint('Reviews data: $reviews');

        emit(ReviewLoaded(reviews));
      },
    );
  }

  Future<void> getCommunityReviews(String movieId) async {
    debugPrint('Fetching community reviews for movie: $movieId');

    emit(ReviewLoading());

    final result = await getCommunityReviewsUsecase(movieId);

    result.fold(
      (failure) {
        debugPrint('Reviews API failed: $failure');
        emit(ReviewError(failure));
      },
      (reviews) {
        debugPrint('Reviews fetched: ${reviews.length}');
        debugPrint('Reviews data: $reviews');

        emit(ReviewLoaded(reviews));
      },
    );
  }

  Future<void> toggleReviewLike(String reviewId) async {
    debugPrint('Toggling review like for: $reviewId');

    final result = await toggleReviewLikeUsecase(reviewId);

    result.fold(
      (failure) {
        debugPrint('Reviews API failed: $failure');
      },
      (_) {
        debugPrint('Review Toggle Success');
      },
    );
  }

  Future<void> addReview(String movieId, String reviewText) async {
    debugPrint('Adding review for movie: $movieId');

    // emit(ReviewLoading());

    final result = await addReviewUsecase((movieId, reviewText));

    result.fold(
      (failure) {
        debugPrint('Add Review API failed: $failure');
        emit(ReviewError(failure));
      },
      (_) {
        debugPrint('Review added successfully');
        emit(ReviewAdded());
      },
    );
  }

  Future<void> editReview(String movieId, String reviewText) async {
    debugPrint('Editing review for movie: $movieId');

    final result = await editReviewUsecase((movieId, reviewText));

    result.fold(
      (failure) {
        debugPrint('Edit Review API failed: $failure');
        emit(ReviewError(failure));
      },
      (_) {
        debugPrint('Review Edit successful');
        getMyReviews();
      },
    );
  }

  Future<void> deleteReview(String movieId) async {
    debugPrint('Deleting review for movie: $movieId');

    final result = await deleteReviewUsecase(movieId);

    result.fold(
      (failure) {
        debugPrint('Delete Review API failed: $failure');
        emit(ReviewError(failure));
      },
      (_) {
        debugPrint('Review deletion successful');
        getMyReviews();
      },
    );
  }

  Future<void> shareReview(String reviewId) async {
    debugPrint('Sharing review: $reviewId');

    final currentState = state;

    final result = await shareReviewUsecase(reviewId);

    result.fold(
      (failure) {
        debugPrint('Share Review API failed: $failure');

        if (currentState is ReviewLoaded) {
          emit(ReviewShareFailure(currentState.reviews, reviewId, failure));
        }
      },
      (shareReview) {
        debugPrint('Review sharing successful');

        if (currentState is ReviewLoaded) {
          emit(ReviewShareSuccess(currentState.reviews, reviewId, shareReview));
        }
      },
    );
  }
}
