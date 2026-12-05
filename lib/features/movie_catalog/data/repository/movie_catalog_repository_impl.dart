import 'package:dartz/dartz.dart';
import 'package:plotline_mobile/features/movie_catalog/data/sources/movie_catalog_remote_data_source.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/entity/movie_entity.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/repository/movie_catalog_repository.dart';

class MovieCatalogRepositoryImpl implements MovieCatalogRepository {
  final MovieCatalogRemoteDataSource remoteDataSource;

  MovieCatalogRepositoryImpl({required this.remoteDataSource});

  @override
  Future<Either<String, List<MovieEntity>>> getTrendingMovies() async {
    final result = await remoteDataSource.getTmdbTrendingMovies();

    return result.fold(
      (error) async => Left<String, List<MovieEntity>>(error),
      (movies) async => Right<String, List<MovieEntity>>(movies),
    );
  }

  @override
  Future<Either<String, List<MovieEntity>>> getTopRatedMovies() async {
    final result = await remoteDataSource.getTopRatedMovies();

    return result.fold(
      (error) async => Left<String, List<MovieEntity>>(error),
      (movies) async => Right<String, List<MovieEntity>>(movies),
    );
  }

  @override
  Future<Either<String, Unit>> updateProfileCover(String backdropPath) async {
    final result = await remoteDataSource.updateProfileCover(backdropPath);

    return result.fold(
      (error) => Left<String, Unit>(error),
      (unit) => Right<String, Unit>(unit),
    );
  }

  @override
  Future<Either<String, List<MovieEntity>>> searchMovies(String title) async {
    final result = await remoteDataSource.searchMovies(title);

    return result.fold(
      (error) async => Left<String, List<MovieEntity>>(error),
      (movies) async => Right<String, List<MovieEntity>>(movies),
    );
  }

  @override
  Future<Either<String, MovieEntity>> getMovieById(String id) async {
    final result = await remoteDataSource.getMovieById(id);

    return result.fold(
      (error) async => Left<String, MovieEntity>(error),
      (movie) async => Right<String, MovieEntity>(movie),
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
}
