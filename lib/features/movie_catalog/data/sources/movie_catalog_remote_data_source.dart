import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/core/configs/api/api_endpoints.dart';
import 'package:plotline_mobile/core/network/api_client.dart';
import 'package:plotline_mobile/features/movie_catalog/data/models/movie_model.dart';

abstract class MovieCatalogRemoteDataSource {
  Future<Either<String, List<MovieModel>>> getTmdbTrendingMovies();

  Future<Either<String, List<MovieModel>>> getTopRatedMovies();

  Future<Either<String, Unit>> updateProfileCover(String backdropPath);

  Future<Either<String, Unit>> addWatchedMovie(String title);

  Future<Either<String, Unit>> removeMovieFromHistory(String movieId);

  Future<Either<String, List<MovieModel>>> searchMovies(String title);

  Future<Either<String, MovieModel>> getMovieById(String id);
}

class MovieCatalogRemoteDataSourceImpl implements MovieCatalogRemoteDataSource {
  final ApiClient apiClient;

  MovieCatalogRemoteDataSourceImpl({required this.apiClient});

  @override
  Future<Either<String, List<MovieModel>>> getTmdbTrendingMovies() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.trendingMovies);

      if (response.statusCode == 200) {
        final trendingMovies = response.data as List<dynamic>;

        return Right(
          trendingMovies
              .map(
                (movie) => MovieModel.fromJson(
                  Map<String, dynamic>.from(movie as Map),
                ),
              )
              .toList(),
        );
      }

      return Left("Failed to fetch trending movies.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<MovieModel>>> getTopRatedMovies() async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.topRatedMovies);

      if (response.statusCode == 200) {
        final topRatedMovies = response.data as List<dynamic>;

        return Right(
          topRatedMovies
              .map(
                (movie) => MovieModel.fromJson(
                  Map<String, dynamic>.from(movie as Map),
                ),
              )
              .toList(),
        );
      }

      return Left("Failed to fetch top-rated movies.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, Unit>> updateProfileCover(String backdropPath) async {
    try {
      final response = await apiClient.dio.put(
        ApiEndpoints.editProfile,
        data: {'cover': backdropPath},
      );

      if (response.statusCode == 200) {
        return Right(unit);
      }

      return Left('Failed to update profile cover');
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, List<MovieModel>>> searchMovies(String title) async {
    try {
      final response = await apiClient.dio.get(
        ApiEndpoints.searchMovies(title),
      );

      if (response.statusCode == 200) {
        final searchResults = response.data['movies'] as List<dynamic>;

        return Right(
          searchResults
              .map(
                (movie) => MovieModel.fromJson(
                  Map<String, dynamic>.from(movie as Map),
                ),
              )
              .toList(),
        );
      }

      return Left("Failed to fetch search results.");
    } catch (e) {
      return Left(e.toString());
    }
  }

  @override
  Future<Either<String, MovieModel>> getMovieById(String id) async {
    try {
      final response = await apiClient.dio.get(ApiEndpoints.getMovieById(id));

      if (response.statusCode == 200) {
        final movie = response.data['movie'];

        return Right(MovieModel.fromJson(Map<String, dynamic>.from(movie)));
      }

      return Left('Failed to fetch movie details.');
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
}
