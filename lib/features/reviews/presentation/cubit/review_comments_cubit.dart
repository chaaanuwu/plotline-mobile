import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_all_review_comments_usecase.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_state.dart';

class ReviewCommentsCubit extends Cubit<ReviewCommentsState> {
  final GetAllReviewCommentsUsecase getAllReviewCommentsUsecase;

  ReviewCommentsCubit({required this.getAllReviewCommentsUsecase})
    : super(ReviewCommentsInitial());

  Future<void> getAllReviewComments(String reviewId) async {
    emit(ReviewCommentsLoading());

    final result = await getAllReviewCommentsUsecase(reviewId);

    result.fold(
      (failure) {
        debugPrint("Get all review comments error: $failure");
        emit(ReviewCommentsError());
      },
      (comments) {
        debugPrint("Get all review comments success");
        emit(ReviewCommentsLoaded(reviewComments: comments));
      },
    );
  }
}
