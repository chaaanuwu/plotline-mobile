import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/entity/share_review_entity.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';

class ShareReviewUsecase
    implements UseCase<Either<String, ShareReviewEntity>, String> {
  final ReviewRepository repository;

  ShareReviewUsecase({required this.repository});

  @override
  Future<Either<String, ShareReviewEntity>> call(String reviewId) {
    return repository.shareReview(reviewId);
  }
}
