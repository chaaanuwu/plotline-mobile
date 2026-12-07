import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/usecase/usecase.dart';
import 'package:plotline_mobile/features/watchlist/domain/repository/watchlist_repository.dart';

class AddMovieToWatchlistUsecase
    implements UseCase<Either<String, Unit>, String> {
  final WatchlistRepository repository;

  AddMovieToWatchlistUsecase({required this.repository});

  @override
  Future<Either<String, Unit>> call(String params) {
    return repository.addToWatchlist(params);
  }
}
