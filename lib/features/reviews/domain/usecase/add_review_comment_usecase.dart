import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class AddReviewCommentUsecase
    implements UseCase<Either<String, Unit>, (String, String)> {
  final ReviewRepository repository;

  AddReviewCommentUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call((String, String) params) {
    final (movieId, commentText) = params;
    return repository.addReviewComment(movieId, commentText);
  }
}
