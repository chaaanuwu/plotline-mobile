import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:plotline_mobile/core/configs/api/api_endpoints.dart';
import 'package:plotline_mobile/core/network/api_client.dart';
import 'package:plotline_mobile/features/history/data/models/history_model.dart';
import 'package:plotline_mobile/features/history/data/models/history_result_model.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_entity.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_result_entity.dart';

abstract class HistoryRemoteDataSource {
  Future<Either<String, HistoryResultEntity>> getHistory(
    String? userId,
    int page,
  );

  Future<Either<String, HistoryEntity?>> getMovieHistory(String movieId);

  Future<Either<String, Unit>> addWatchedMovie(String title);

  Future<Either<String, Unit>> removeMovieFromHistory(String movieId);

  Future<Either<String, Unit>> updateMovieRating(String movieId, int rating);
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final ApiClient apiClient;

  HistoryRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<String, HistoryResultEntity>> getHistory(
    String? userId,
    int page,
  ) async {
    try {
      final req = userId == null
          ? ApiEndpoints.history()
          : ApiEndpoints.history(userId);

      final response = await apiClient.dio.get(
        req,
        queryParameters: {'page': page},
      );

      if (response.statusCode == 200) {
        final result = HistoryResultModel.fromJson(
          Map<String, dynamic>.from(response.data as Map),
        );

        return Right(result);
      }

      return Left('Failed to fetch history');
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, HistoryEntity?>> getMovieHistory(String movieId) async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.isWatched(movieId));

      if (response.statusCode == 200) {
        final data = response.data['data'];

        if (data == null) {
          return const Right(null);
        }

        return Right(HistoryModel.fromJson(data));
      }

      return Left('Failed to fetch history');
    } on DioException catch (e) {
      final errorMessage = e.response?.data?['message'] as String?;

      return Left(errorMessage ?? "Failed to get movie history.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> addWatchedMovie(String title) async {
    try {
      final response = await apiClient.dio.post(
        ApiEndpoints.addWatchedMovie(),
        data: {'title': title},
      );

      if (response.statusCode == 201) {
        return Right(unit);
      }

      return Left('Failed to add movie to watched list.');
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> removeMovieFromHistory(String movieId) async {
    try {
      final response = await apiClient.dio.delete(
        ApiEndpoints.removeWatchedMovie(movieId),
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left('Failed to remove movie from history.');
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> updateMovieRating(
    String movieId,
    int rating,
  ) async {
    try {
      final response = await apiClient.dio.put(
        ApiEndpoints.updateMovieRating(movieId),
        data: {'rating': rating},
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left('Failed to update movie rating.');
    } on DioException catch (e) {
      final errorMessage = e.response?.data?['message'] as String?;

      return Left(errorMessage ?? "Failed to update movie rating.");
    } catch (e) {
      return Left(e.toString());
    }
  }
}
