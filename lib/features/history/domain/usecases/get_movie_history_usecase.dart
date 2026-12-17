import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_entity.dart';
import 'package:plotline_mobile/features/history/domain/repository/history_repository.dart';

class GetMovieHistoryUsecase
    implements UseCase<Either<String, HistoryEntity?>, GetMovieHistoryParams> {
  final HistoryRepository repository;

  GetMovieHistoryUsecase({required this.repository});

  @override
  Future<Either<String, HistoryEntity?>> call(GetMovieHistoryParams params) {
    return repository.getMovieHistory(params.movieId);
  }
}

class GetMovieHistoryParams {
  final String movieId;

  GetMovieHistoryParams({required this.movieId});
}
