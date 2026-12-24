import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:plotline_mobile/common/helpers/app_snackbar.dart';
import 'package:plotline_mobile/core/configs/urls/image_config.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/entity/movie_entity.dart';
import 'package:plotline_mobile/features/movies/presentation/cubit/movie_details/movie_details_cubit.dart';
import 'package:plotline_mobile/features/movies/presentation/cubit/movie_details/movie_details_state.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/community_reviews_section.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/history_section.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/movie_backdrop.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/movie_details_actions.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/movie_details_header.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/movie_metadata_row.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/movie_overview_section.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/movie_release_status.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/rating_sheet.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/remove_watched_bottom_sheet.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/movie_details/user_rating.dart';
import 'package:plotline_mobile/features/movies/presentation/widgets/skeletons/movie_details/movie_details_skeleton.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_state.dart';
import 'package:plotline_mobile/features/reviews/presentation/pages/movie_reviews_page.dart';
import 'package:plotline_mobile/service_locator.dart';

class MovieDetailsPage extends StatelessWidget {
  final MovieEntity? movie;
  final String? movieId;

  const MovieDetailsPage({super.key, this.movie, this.movieId})
    : assert(
        movie != null || movieId != null,
        'Either movie or movieId must be provided.',
      );

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<MovieDetailsCubit>(
          create: (_) {
            final cubit = sl<MovieDetailsCubit>();

            if (movie != null) {
              cubit.initialize(movie!);
            } else {
              cubit.loadMovieById(movieId!);
            }

            return cubit;
          },
        ),
        BlocProvider<ReviewCubit>(create: (_) => sl<ReviewCubit>()),
      ],
      child: BlocListener<ReviewCubit, ReviewState>(
        listener: (context, reviewState) {
          if (reviewState is ReviewError) {
            AppSnackBar.showError(context, reviewState.message);
          }

          if (reviewState is ReviewAdded) {
            AppSnackBar.showSuccess(context, 'Review added successfully!');
          }
        },
        child: BlocBuilder<MovieDetailsCubit, MovieDetailsState>(
          builder: (context, state) {
            if (state is MovieDetailsLoaded) {
              return _buildMovieDetails(context, state);
            }

            if (state is MovieDetailsError) {
              return _buildError(context, state.message);
            }

            return const Scaffold(body: Center(child: MovieDetailsSkeleton()));
          },
        ),
      ),
    );
  }

  Widget _buildError(BuildContext context, String message) {
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48),

            const SizedBox(height: 12),

            Text(message),

            const SizedBox(height: 16),

            ElevatedButton(
              onPressed: () {
                final cubit = context.read<MovieDetailsCubit>();

                if (movie != null) {
                  cubit.initialize(movie!);
                } else {
                  cubit.loadMovieById(movieId!);
                }
              },
              child: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMovieDetails(BuildContext context, MovieDetailsLoaded state) {
    final movie = state.movie;

    final screenHeight = MediaQuery.sizeOf(context).height;
    final screenWidth = MediaQuery.sizeOf(context).width;

    final backdropHeight = screenHeight * 0.42;
    final posterWidth = screenWidth * 0.42;
    final posterHeight = posterWidth * 1.5;

    final coverCardWidth = screenWidth * 0.48;
    final coverCardHeight = coverCardWidth * 0.6;

    final isReleased =
        MovieReleaseStatus(movie: movie).releaseStatus == 'RELEASED';

    return Scaffold(
      body: SingleChildScrollView(
        child: Stack(
          children: [
            // Backdrop, gradient, and back button
            MovieBackdrop(
              movie: movie,
              height: backdropHeight,
              setAsProfileCover: () {
                context.read<MovieDetailsCubit>().updateProfileCover();
              },
            ),

            // Main movie content
            Padding(
              padding: EdgeInsets.only(
                top: backdropHeight - posterHeight * 0.9,
                bottom: 32,
              ),
              child: SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      // Poster, title, and genres
                      MovieDetailsHeader(
                        movie: movie,
                        posterWidth: posterWidth,
                        posterHeight: posterHeight,
                      ),

                      const SizedBox(height: 14),

                      // Your rating
                      if (state.isInHistory && state.historyRating != null)
                        UserRatingStars(rating: state.historyRating!),

                      const SizedBox(height: 8),

                      // Year, rating, language, and details
                      MovieMetadataRow(movie: movie),

                      const SizedBox(height: 8),

                      // Release status
                      MovieReleaseStatus(movie: movie),

                      const SizedBox(height: 12),

                      // Watched, watchlist, and review actions
                      MovieDetailsActions(
                        movieTitle: movie.title,
                        isInHistory: state.isInHistory,
                        isHistoryLoading: state.isHistoryLoading,
                        releasedStatus: isReleased,

                        // Watchlist status
                        isInWatchlist: state.isWatchlisted,
                        isWatchlistLoading: state.isWatchlistLoading,

                        onMarkWatched: () async {
                          final cubit = context.read<MovieDetailsCubit>();

                          if (state.isInHistory) {
                            showModalBottomSheet<void>(
                              context: context,
                              backgroundColor: Colors.transparent,
                              isScrollControlled: true,
                              builder: (sheetContext) {
                                return RemoveWatchedBottomSheet(
                                  onRemove: () {
                                    Navigator.pop(sheetContext);
                                    cubit.removeMovieFromHistory(movie.movieId);
                                  },
                                );
                              },
                            );
                          } else {
                            await cubit.addMovieToHistory(movie.title);

                            if (!context.mounted) return;

                            final updatedState = cubit.state;

                            if (updatedState is! MovieDetailsLoaded ||
                                !updatedState.isInHistory ||
                                updatedState.isHistoryLoading) {
                              return;
                            }

                            // Fetch and cache the newly created history record.
                            final history = await cubit.checkHistoryStatus(
                              movie.movieId,
                            );

                            if (history == null || !context.mounted) return;

                            // Show rating sheet.
                            final selectedRating = await RatingSheet.show(
                              context,
                            );

                            if (!context.mounted || selectedRating == null) {
                              return;
                            }

                            // Update using the cached history ID.
                            await cubit.updateMovieRating(
                              history.id,
                              selectedRating,
                            );
                          }
                        },

                        // Watchlist status
                        onToggleWatchlist: () {
                          final cubit = context.read<MovieDetailsCubit>();

                          if (state.isWatchlisted) {
                            cubit.removeMovieFromWatchlist(movie.movieId);
                          } else {
                            cubit.addMovieToWatchlist(movie.title);
                          }
                        },

                        onWriteReview: (review) {
                          context.read<ReviewCubit>().addReview(
                            movie.movieId,
                            review,
                          );
                        },
                      ),

                      const SizedBox(height: 32),

                      // Movie overview
                      MovieOverviewSection(movie: movie),

                      const SizedBox(height: 32),

                      if (state.historyRecord != null)
                        HistorySection(
                          title: movie.title,
                          cover:
                              '${ImageConfig.tmdbBackdropBaseUrl}${movie.backdropPath}',
                          watchedDate: state.historyRecord!.watchedAt,
                          height: coverCardHeight,
                          width: coverCardWidth,
                        ),

                      const SizedBox(height: 32),

                      // Community reviews
                      CommunityReviewsSection(
                        onSeeReviewsTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  MovieReviewsPage(movie: movie),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
