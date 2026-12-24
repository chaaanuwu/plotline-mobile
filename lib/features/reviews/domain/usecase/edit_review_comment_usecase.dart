import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class EditReviewCommentUsecase
    implements UseCase<Either<String, Unit>, (String, String, String)> {
  final ReviewRepository repository;

  EditReviewCommentUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call((String, String, String) params) {
    final (reviewId, commentId, commentText) = params;
    return repository.editReviewComment(reviewId, commentId, commentText);
  }
}
