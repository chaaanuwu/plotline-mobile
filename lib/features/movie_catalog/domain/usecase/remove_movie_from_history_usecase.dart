import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/repository/movie_catalog_repository.dart';

class RemoveMovieFromHistoryUsecase
    implements UseCase<Either<String, Unit>, String> {
  final MovieCatalogRepository repository;

  RemoveMovieFromHistoryUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call(String params) {
    return repository.removeMovieFromHistory(params);
  }
}
