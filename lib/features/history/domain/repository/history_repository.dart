import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_entity.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_result_entity.dart';

abstract class HistoryRepository {
  Future<Either<String, HistoryResultEntity>> getHistory(
    String? userId,
    int page,
  );

  Future<Either<String, HistoryEntity?>> getMovieHistory(String movieId);

  Future<Either<String, Unit>> addMovieToHistory(String title);

  Future<Either<String, Unit>> removeMovieFromHistory(String movieId);

  Future<Either<String, Unit>> updateMovieRating(String movieId, int rating);
}
