import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/features/history/domain/entity/history_entity.dart';
import 'package:plotline_mobile/features/history/domain/usecases/get_movie_history_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/entity/movie_entity.dart';
import 'package:plotline_mobile/features/history/domain/usecases/add_watched_movie_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/get_movie_by_id_usecase.dart';
import 'package:plotline_mobile/features/history/domain/usecases/remove_movie_from_history_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/update_profile_cover_usecase.dart';
import 'package:plotline_mobile/features/history/domain/usecases/update_movie_rating_usecase.dart';
import 'package:plotline_mobile/features/movies/presentation/cubit/movie_details/movie_details_state.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/add_movie_to_watchlist_usecase.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/get_is_in_watchlist_usecase.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/remove_movie_from_watchlist_usecase.dart';

class MovieDetailsCubit extends Cubit<MovieDetailsState> {
  final GetMovieByIdUsecase getMovieByIdUsecase;
  final UpdateProfileCoverUsecase updateProfileCoverUsecase;
  final GetIsInWatchlistUsecase isMovieWatchlistedUsecase;
  final GetMovieHistoryUsecase getMovieHistoryUsecase;
  final AddWatchedMovieUsecase addWatchedMovieUsecase;
  final RemoveMovieFromHistoryUsecase removeMovieFromHistoryUsecase;
  final AddMovieToWatchlistUsecase addMovieToWatchlistUsecase;
  final RemoveMovieFromWatchlistUsecase removeMovieFromWatchlistUsecase;
  final UpdateMovieRatingUsecase updateMovieRatingUsecase;

  MovieDetailsCubit({
    required this.getMovieByIdUsecase,
    required this.updateProfileCoverUsecase,
    required this.isMovieWatchlistedUsecase,
    required this.getMovieHistoryUsecase,
    required this.addWatchedMovieUsecase,
    required this.removeMovieFromHistoryUsecase,
    required this.addMovieToWatchlistUsecase,
    required this.removeMovieFromWatchlistUsecase,
    required this.updateMovieRatingUsecase,
  }) : super(MovieDetailsInitial());

  // Load movie details using movie ID
  Future<void> loadMovieById(String movieId) async {
    emit(MovieDetailsLoading());

    final result = await getMovieByIdUsecase(movieId);

    if (isClosed) return;

    await result.fold(
      (error) async {
        emit(MovieDetailsError(error));
      },
      (movie) async {
        emit(
          MovieDetailsLoaded(
            movie: movie,
            movieRatingStatus: MovieRatingStatus.initial,
          ),
        );

        await Future.wait([
          checkWatchlistStatus(movie.movieId),
          checkHistoryStatus(movie.movieId),
        ]);
      },
    );
  }

  // Initialize with an existing movie
  Future<void> initialize(MovieEntity movie) async {
    emit(
      MovieDetailsLoaded(
        movie: movie,
        movieRatingStatus: MovieRatingStatus.initial,
      ),
    );

    await Future.wait([
      checkWatchlistStatus(movie.movieId),
      checkHistoryStatus(movie.movieId),
    ]);
  }

  // Check whether movie is in history
  
Future<HistoryEntity?> checkHistoryStatus(String movieId) async {
  final currentState = state;

  if (currentState is! MovieDetailsLoaded) return null;
  if (currentState.movie.movieId != movieId) return null;

  emit(
    currentState.copyWith(
      isHistoryLoading: true,
      clearHistoryError: true,
    ),
  );

  final result = await getMovieHistoryUsecase(
    GetMovieHistoryParams(movieId: movieId),
  );

  if (isClosed) return null;

  final latestState = state;

  if (latestState is! MovieDetailsLoaded) return null;
  if (latestState.movie.movieId != movieId) return null;

  return result.fold(
    (error) {
      emit(
        latestState.copyWith(
          isHistoryLoading: false,
          historyError: error,
        ),
      );

      return null;
    },
    (history) {
      emit(
        latestState.copyWith(
          isInHistory: history != null,
          historyRecord: history,
          historyRating: history?.rating?.toDouble(),
          isHistoryLoading: false,
          clearHistoryError: true,
          clearHistoryRecord: history == null,
          clearHistoryRating: history?.rating == null,
        ),
      );

      return history;
    },
  );
}


  // Check whether movie is in watchlist
  Future<void> checkWatchlistStatus(String movieId) async {
    final currentState = state;

    if (currentState is! MovieDetailsLoaded) return;

    if (currentState.movie.movieId != movieId) return;

    emit(
      currentState.copyWith(
        isWatchlistLoading: true,
        clearWatchlistError: true,
      ),
    );

    final result = await isMovieWatchlistedUsecase(
      IsInWatchlistParams(movieId: movieId),
    );

    if (isClosed) return;

    final latestState = state;

    if (latestState is! MovieDetailsLoaded) return;

    if (latestState.movie.movieId != movieId) return;

    result.fold(
      (error) {
        emit(
          latestState.copyWith(
            isWatchlistLoading: false,
            watchlistError: error,
          ),
        );
      },
      (isWatchlisted) {
        emit(
          latestState.copyWith(
            isWatchlisted: isWatchlisted,
            isWatchlistLoading: false,
            clearWatchlistError: true,
          ),
        );
      },
    );
  }

  // Add movie to history
  Future<void> addMovieToHistory(String title) async {
    final currentState = state;

    if (currentState is! MovieDetailsLoaded) return;

    if (currentState.movie.title != title) return;

    emit(
      currentState.copyWith(isHistoryLoading: true, clearHistoryError: true),
    );

    final result = await addWatchedMovieUsecase(title);

    if (isClosed) return;

    final latestState = state;

    if (latestState is! MovieDetailsLoaded) return;

    if (latestState.movie.title != title) return;

    result.fold(
      (error) {
        emit(
          latestState.copyWith(isHistoryLoading: false, historyError: error),
        );
      },
      (_) {
        final updatedState = latestState.copyWith(
          isInHistory: true,
          isWatchlisted: false,
          isHistoryLoading: false,
          clearHistoryError: true,
        );
        emit(updatedState);
      },
    );
  }

  // Remove movie from history
  Future<void> removeMovieFromHistory(String movieId) async {
    final currentState = state;

    if (currentState is! MovieDetailsLoaded) return;

    if (currentState.movie.movieId != movieId) return;

    emit(
      currentState.copyWith(isHistoryLoading: true, clearHistoryError: true),
    );

    final result = await removeMovieFromHistoryUsecase(movieId);

    if (isClosed) return;

    final latestState = state;

    if (latestState is! MovieDetailsLoaded) return;

    if (latestState.movie.movieId != movieId) return;

    result.fold(
      (error) {
        emit(
          latestState.copyWith(isHistoryLoading: false, historyError: error),
        );
      },
      (_) {
        final updatedState = latestState.copyWith(
          isInHistory: false,
          isHistoryLoading: false,
          clearHistoryError: true,
        );
        emit(updatedState);
      },
    );
  }

  // Add movie to watchlist
  Future<void> addMovieToWatchlist(String title) async {
    final currentState = state;

    if (currentState is! MovieDetailsLoaded) return;

    if (currentState.movie.title != title) return;

    emit(
      currentState.copyWith(
        isWatchlistLoading: true,
        clearWatchlistError: true,
      ),
    );

    final result = await addMovieToWatchlistUsecase(title);

    if (isClosed) return;

    final latestState = state;

    if (latestState is! MovieDetailsLoaded) return;

    if (latestState.movie.title != title) return;

    result.fold(
      (error) {
        emit(
          latestState.copyWith(
            isWatchlistLoading: false,
            watchlistError: error,
          ),
        );
      },
      (_) {
        final updatedState = latestState.copyWith(
          isWatchlisted: true,
          isWatchlistLoading: false,
          clearWatchlistError: true,
        );
        emit(updatedState);
      },
    );
  }

  // Remove movie from watchlist
  Future<void> removeMovieFromWatchlist(String movieId) async {
    final currentState = state;

    if (currentState is! MovieDetailsLoaded) return;

    if (currentState.movie.movieId != movieId) return;

    emit(
      currentState.copyWith(
        isWatchlistLoading: true,
        clearWatchlistError: true,
      ),
    );

    final result = await removeMovieFromWatchlistUsecase(movieId);

    if (isClosed) return;

    final latestState = state;

    if (latestState is! MovieDetailsLoaded) return;

    if (latestState.movie.movieId != movieId) return;

    result.fold(
      (error) {
        emit(
          latestState.copyWith(
            isWatchlistLoading: false,
            watchlistError: error,
          ),
        );
      },
      (_) {
        final updatedState = latestState.copyWith(
          isWatchlisted: false,
          isWatchlistLoading: false,
          clearWatchlistError: true,
        );
        emit(updatedState);
      },
    );
  }

  // Update Movie Rating
  
Future<void> updateMovieRating(
  String historyId,
  int rating,
) async {
  final currentState = state;

  if (currentState is! MovieDetailsLoaded) return;

  if (currentState.historyRecord?.id != historyId) return;

  emit(
    currentState.copyWith(
      movieRatingStatus: MovieRatingStatus.loading,
      clearMovieRatingError: true,
    ),
  );

  final result = await updateMovieRatingUsecase(
    (historyId, rating),
  );

  if (isClosed) return;

  final latestState = state;

  if (latestState is! MovieDetailsLoaded) return;

  result.fold(
    (error) {
      debugPrint('Failed to update movie rating: $error');

      emit(
        latestState.copyWith(
          movieRatingStatus: MovieRatingStatus.error,
          movieRatingError: error,
        ),
      );
    },
    (_) {
      debugPrint('Movie rating updated successfully.');

      emit(
        latestState.copyWith(
          movieRatingStatus: MovieRatingStatus.success,
          historyRating: rating.toDouble(),
        ),
      );
    },
  );
}


  // Update profile cover using movie backdrop
  Future<void> updateProfileCover() async {
    final currentState = state;

    if (currentState is! MovieDetailsLoaded) return;

    if (currentState.profileCoverStatus == ProfileCoverStatus.loading) {
      return;
    }

    final movie = currentState.movie;

    if (movie.backdropPath.isEmpty) {
      emit(
        currentState.copyWith(
          profileCoverStatus: ProfileCoverStatus.error,
          profileCoverError: 'This movie has no backdrop available.',
        ),
      );
      return;
    }

    emit(
      currentState.copyWith(
        profileCoverStatus: ProfileCoverStatus.loading,
        clearProfileCoverError: true,
      ),
    );

    final result = await updateProfileCoverUsecase(movie.backdropPath);

    if (isClosed) return;

    final latestState = state;

    if (latestState is! MovieDetailsLoaded) return;

    result.fold(
      (error) {
        emit(
          latestState.copyWith(
            profileCoverStatus: ProfileCoverStatus.error,
            profileCoverError: error,
          ),
        );
      },
      (_) {
        emit(
          latestState.copyWith(
            profileCoverStatus: ProfileCoverStatus.success,
            clearProfileCoverError: true,
          ),
        );
      },
    );
  }
}
