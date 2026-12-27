import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class DeleteReviewUsecase implements UseCase<Either<String, Unit>, String> {
  final ReviewRepository repository;

  DeleteReviewUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call(String params) {
    final movieId = params;
    return repository.deleteReview(movieId);
  }
}
