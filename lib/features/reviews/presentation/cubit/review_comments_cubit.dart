import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/add_review_comment_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/delete_review_comment_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/edit_review_comment_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_all_review_comments_usecase.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_state.dart';

class ReviewCommentsCubit extends Cubit<ReviewCommentsState> {
  final GetAllReviewCommentsUsecase getAllReviewCommentsUsecase;
  final AddReviewCommentUsecase addReviewCommentUsecase;
  final EditReviewCommentUsecase editReviewCommentUsecase;
  final DeleteReviewCommentUsecase deleteReviewCommentUsecase;

  ReviewCommentsCubit({
    required this.getAllReviewCommentsUsecase,
    required this.addReviewCommentUsecase,
    required this.editReviewCommentUsecase,
    required this.deleteReviewCommentUsecase,
  }) : super(ReviewCommentsInitial());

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

  Future<void> addReviewComment(String reviewId, String commentText) async {
    final result = await addReviewCommentUsecase((reviewId, commentText));

    result.fold(
      (failure) {
        debugPrint("Add comment failure: $failure");
        emit(ReviewCommentsError());
      },
      (_) {
        debugPrint("Adding comment success");
        getAllReviewComments(reviewId);
      },
    );
  }

  Future<void> editReviewComment(
    String reviewId,
    String commentId,
    String commentText,
  ) async {
    final result = await editReviewCommentUsecase((
      reviewId,
      commentId,
      commentText,
    ));

    result.fold(
      (failure) {
        debugPrint("Edit comment failure: $failure");
        emit(ReviewCommentsError());
      },
      (_) {
        debugPrint("Edit comment success");
        getAllReviewComments(reviewId);
      },
    );
  }

  Future<void> deleteReviewComment(String reviewId, String commentId) async {
    final result = await deleteReviewCommentUsecase((reviewId, commentId));

    result.fold(
      (failure) {
        debugPrint("Delete comment failure: $failure");
        emit(ReviewCommentsError());
      },
      (_) {
        debugPrint("Deleting comment success");
        getAllReviewComments(reviewId);
      },
    );
  }
}
