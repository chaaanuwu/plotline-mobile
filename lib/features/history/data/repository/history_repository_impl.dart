import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/features/history/data/sources/history_remote_data_source.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_entity.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_result_entity.dart';
import 'package:plotline_mobile/features/history/domain/repository/history_repository.dart';

class HistoryRepositoryImpl implements HistoryRepository {
  final HistoryRemoteDataSource remoteDataSource;

  HistoryRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, HistoryResultEntity>> getHistory(
    String? userId,
    int page,
  ) async {
    final result = await remoteDataSource.getHistory(userId, page);

    return result.fold(
      (error) async => Left<String, HistoryResultEntity>(error),
      (history) async => Right<String, HistoryResultEntity>(history),
    );
  }

  @override
  Future<Either<String, HistoryEntity?>> getMovieHistory(String movieId) async {
    final result = await remoteDataSource.getMovieHistory(movieId);

    return result.fold(
      (error) async => Left<String, HistoryEntity?>(error),
      (history) => Right<String, HistoryEntity?>(history),
    );
  }

  @override
  Future<Either<String, Unit>> addMovieToHistory(String title) async {
    final result = await remoteDataSource.addWatchedMovie(title);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (unit) async => Right<String, Unit>(unit),
    );
  }

  @override
  Future<Either<String, Unit>> removeMovieFromHistory(String movieId) async {
    final result = await remoteDataSource.removeMovieFromHistory(movieId);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (unit) async => Right<String, Unit>(unit),
    );
  }

  @override
  Future<Either<String, Unit>> updateMovieRating(
    String movieId,
    int rating,
  ) async {
    final result = await remoteDataSource.updateMovieRating(movieId, rating);

    return result.fold(
      (error) async => Left<String, Unit>(error),
      (result) async => Right<String, Unit>(result),
    );
  }
}
