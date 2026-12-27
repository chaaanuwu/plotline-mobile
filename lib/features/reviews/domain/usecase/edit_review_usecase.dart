import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class EditReviewUsecase
    implements UseCase<Either<String, Unit>, (String, String)> {
  final ReviewRepository repository;

  EditReviewUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call((String, String) params) {
    final (movieId, reviewText) = params;
    return repository.editReview(movieId, reviewText);
  }
}
