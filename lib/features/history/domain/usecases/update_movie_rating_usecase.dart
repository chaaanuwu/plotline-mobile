import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/history/domain/repository/history_repository.dart';
class UpdateMovieRatingUsecase
    implements UseCase<Either<String, Unit>, (String, int)> {
  final HistoryRepository repository;

  UpdateMovieRatingUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call((String, int) params) {
    final (movieId, rating) = params;
    return repository.updateMovieRating(movieId, rating);
  }
}
