import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/review_comments_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class GetAllReviewCommentsUsecase
    implements UseCase<Either<String, List<ReviewCommentsEntity>>, String> {
  final ReviewRepository repository;

  GetAllReviewCommentsUsecase({required this.repository});

  @override
  Future<Either<String, List<ReviewCommentsEntity>>> call(String reviewId) {
    return repository.getAllReviewComments(reviewId);
  }
}
