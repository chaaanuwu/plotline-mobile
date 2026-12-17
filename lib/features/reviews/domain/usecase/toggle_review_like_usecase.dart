import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class ToggleReviewLikeUsecase implements UseCase<Either<String, Unit>, String> {
  final ReviewRepository repository;

  ToggleReviewLikeUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call(String params) {
    return repository.toggleReviewLike(params);
  }
}
