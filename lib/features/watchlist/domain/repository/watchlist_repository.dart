import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/features/watchlist/domain/entity/watchlist_result_entity.dart';

abstract class WatchlistRepository {
  Future<Either<String, WatchlistResultEntity>> getWatchlist(
    String? userId,
    int page,
  );

  Future<Either<String, bool>> isInWatchlist(String movieId);

  Future<Either<String, Unit>> addToWatchlist(String title);

  Future<Either<String, Unit>> removeFromWatchlist(String movieId);
}
