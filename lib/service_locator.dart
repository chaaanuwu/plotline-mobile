import 'package:get_it/get_it.dart';
import 'package:plotline_mobile/core/network/api_client.dart';
import 'package:plotline_mobile/features/auth/data/repository/auth_repository_impl.dart';
import 'package:plotline_mobile/features/auth/data/sources/auth_local_data_source.dart';
import 'package:plotline_mobile/features/auth/data/sources/auth_remote_data_source.dart';
import 'package:plotline_mobile/features/auth/domain/repository/auth_repository.dart';
import 'package:plotline_mobile/features/auth/domain/usecases/get_saved_auth.dart';
import 'package:plotline_mobile/features/auth/domain/usecases/signin_usecase.dart';
import 'package:plotline_mobile/features/auth/domain/usecases/signup_usecase.dart';
import 'package:plotline_mobile/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:plotline_mobile/features/history/data/repository/history_repository_impl.dart';
import 'package:plotline_mobile/features/history/data/sources/history_remote_data_source.dart';
import 'package:plotline_mobile/features/history/domain/repository/history_repository.dart';
import 'package:plotline_mobile/features/history/domain/usecases/get_history_usecase.dart';
import 'package:plotline_mobile/features/history/domain/usecases/get_movie_history_usecase.dart';
import 'package:plotline_mobile/features/history/presentation/cubit/history_cubit.dart';
import 'package:plotline_mobile/features/movie_catalog/data/repository/movie_catalog_repository_impl.dart';
import 'package:plotline_mobile/features/movie_catalog/data/sources/movie_catalog_remote_data_source.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/repository/movie_catalog_repository.dart';
import 'package:plotline_mobile/features/history/domain/usecases/add_watched_movie_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/get_movie_by_id_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/get_search_movie_results_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/get_top_rated_movies_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/get_trending_movies_usecase.dart';
import 'package:plotline_mobile/features/history/domain/usecases/remove_movie_from_history_usecase.dart';
import 'package:plotline_mobile/features/movie_catalog/domain/usecase/update_profile_cover_usecase.dart';
import 'package:plotline_mobile/features/history/domain/usecases/update_movie_rating_usecase.dart';
import 'package:plotline_mobile/features/movies/presentation/cubit/movie_details/movie_details_cubit.dart';
import 'package:plotline_mobile/features/movies/presentation/cubit/movies/movies_cubit.dart';
import 'package:plotline_mobile/features/profile/data/repository/profile_repository_impl.dart';
import 'package:plotline_mobile/features/profile/data/sources/profile_remote_data_source.dart';
import 'package:plotline_mobile/features/profile/domain/repository/profile_repository.dart';
import 'package:plotline_mobile/features/profile/domain/usecase/get_me_use_case.dart';
import 'package:plotline_mobile/features/profile/domain/usecase/get_user_profile_usecase.dart';
import 'package:plotline_mobile/features/profile/presentation/cubit/profile_cubit.dart';
import 'package:plotline_mobile/features/profile/presentation/cubit/user_profile_cubit.dart';
import 'package:plotline_mobile/features/reviews/data/repository/review_repository_impl.dart';
import 'package:plotline_mobile/features/reviews/data/sources/review_remote_data_source.dart';
import 'package:plotline_mobile/features/reviews/domain/repository/review_repository.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/add_review_comment_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/add_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/delete_review_comment_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/delete_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/edit_review_comment_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/edit_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_all_review_comments_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_community_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_feed_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_my_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/get_user_reviews_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/share_review_usecase.dart';
import 'package:plotline_mobile/features/reviews/domain/usecase/toggle_review_like_usecase.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_comments_cubit.dart';
import 'package:plotline_mobile/features/reviews/presentation/cubit/review_cubit.dart';
import 'package:plotline_mobile/features/search/presentation/cubit/search_cubit.dart';
import 'package:plotline_mobile/features/watchlist/data/repository/watchlist_repository_impl.dart';
import 'package:plotline_mobile/features/watchlist/data/sources/watchlist_remote_data_source.dart';
import 'package:plotline_mobile/features/watchlist/domain/repository/watchlist_repository.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/add_movie_to_watchlist_usecase.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/get_is_in_watchlist_usecase.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/get_watchlist_usecase.dart';
import 'package:plotline_mobile/features/watchlist/domain/usecase/remove_movie_from_watchlist_usecase.dart';
import 'package:plotline_mobile/features/watchlist/presentation/cubit/watchlist_cubit.dart';
import 'package:shared_preferences/shared_preferences.dart';

// GetIt service locator
final sl = GetIt.instance;

// Initialize all application dependencies
Future<void> initializeDependencies() async {
  final prefs = await SharedPreferences.getInstance();

  // CORE
  // API client used for making HTTP requests
  sl.registerSingleton<SharedPreferences>(prefs);
  sl.registerLazySingleton<ApiClient>(
    () => ApiClient(prefs: sl<SharedPreferences>()),
  );

  // AUTH

  // AUTH - DATA SOURCES
  // Remote data source
  // Handles authentication API requests
  sl.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSourceImpl(sl<ApiClient>()),
  );
  // Local data source
  // Handles locally stored authentication data
  sl.registerLazySingleton<AuthLocalDataSource>(
    () => AuthLocalDataSourceImpl(),
  );

  // AUTH - REPOSITORY
  // Repository implementation
  // Connects the domain layer with the remote and local data sources
  sl.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(
      remoteDataSource: sl<AuthRemoteDataSource>(),
      localDataSource: sl<AuthLocalDataSource>(),
    ),
  );

  // AUTH - USE CASES
  // Sign in
  sl.registerLazySingleton<SigninUsecase>(
    () => SigninUsecase(sl<AuthRepository>()),
  );

  // Sign up
  sl.registerLazySingleton<SignupUsecase>(
    () => SignupUsecase(sl<AuthRepository>()),
  );

  // Get currently saved authentication data
  sl.registerLazySingleton<GetSavedAuth>(
    () => GetSavedAuth(sl<AuthRepository>()),
  );

  // AUTH - PRESENTATION
  // AuthBloc manages login and signup authentication states
  // Factory is used because a new AuthBloc should be created
  // whenever a new AuthBloc provider is created.
  sl.registerFactory<AuthBloc>(
    () => AuthBloc(
      signinUsecase: sl<SigninUsecase>(),
      signupUsecase: sl<SignupUsecase>(),
    ),
  );

  // PROFILE

  // PROFILE - DATA SOURCES
  // Remote data source
  sl.registerLazySingleton<ProfileRemoteDataSource>(
    () => ProfileRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  // PROFILE - REPOSITORY
  sl.registerLazySingleton<ProfileRepository>(
    () =>
        ProfileRepositoryImpl(remoteDataSource: sl<ProfileRemoteDataSource>()),
  );

  // PROFILE - USE CASES
  sl.registerLazySingleton<GetMeUseCase>(
    () => GetMeUseCase(repository: sl<ProfileRepository>()),
  );

  sl.registerLazySingleton<GetUserProfileUsecase>(
    () => GetUserProfileUsecase(repository: sl<ProfileRepository>()),
  );

  // PROFILE - PRESENTATION
  // ProfileCubit manages the state of the profile screen
  // Factory is used because a new ProfileCubit should be created
  // whenever a new ProfileCubit provider is created.
  sl.registerLazySingleton<ProfileCubit>(
    () => ProfileCubit(getMeUseCase: sl<GetMeUseCase>()),
  );

  sl.registerFactory<UserProfileCubit>(
    () => UserProfileCubit(getUserProfileUsecase: sl<GetUserProfileUsecase>()),
  );

  // REVIEWS

  // REVIEW DATASOURCE
  sl.registerLazySingleton<ReviewRemoteDataSource>(
    () => ReviewRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  // REVIEW - REPOSITORY
  sl.registerLazySingleton<ReviewRepository>(
    () => ReviewRepositoryImpl(remoteDataSource: sl<ReviewRemoteDataSource>()),
  );

  // REVIEW - USE CASES
  sl.registerLazySingleton<GetMyReviewsUsecase>(
    () => GetMyReviewsUsecase(repository: sl<ReviewRepository>()),
  );

  sl.registerLazySingleton<GetUserReviewsUsecase>(
    () => GetUserReviewsUsecase(repository: sl<ReviewRepository>()),
  );

  sl.registerLazySingleton<GetFeedReviewsUsecase>(
    () => GetFeedReviewsUsecase(repository: sl<ReviewRepository>()),
  );

  sl.registerLazySingleton<GetCommunityReviewsUsecase>(
    () => GetCommunityReviewsUsecase(repository: sl<ReviewRepository>()),
  );

  sl.registerLazySingleton<ToggleReviewLikeUsecase>(
    () => ToggleReviewLikeUsecase(repository: sl<ReviewRepository>()),
  ); // Toggle REVIEW LIKE

  sl.registerLazySingleton<AddReviewUsecase>(
    () => AddReviewUsecase(repository: sl<ReviewRepository>()),
  ); // ADD REVIEW

  sl.registerLazySingleton<EditReviewUsecase>(
    () => EditReviewUsecase(repository: sl<ReviewRepository>()),
  ); // EDIT REVIEW

  sl.registerLazySingleton<DeleteReviewUsecase>(
    () => DeleteReviewUsecase(repository: sl<ReviewRepository>()),
  ); // DELETE REVIEW

  sl.registerLazySingleton<ShareReviewUsecase>(
    () => ShareReviewUsecase(repository: sl<ReviewRepository>()),
  ); // DELETE REVIEW

  // REVIEW COMMENTS
  sl.registerLazySingleton<GetAllReviewCommentsUsecase>(
    () => GetAllReviewCommentsUsecase(repository: sl<ReviewRepository>()),
  ); // GET ALL REVIEW COMMENTS

  sl.registerLazySingleton<AddReviewCommentUsecase>(
    () => AddReviewCommentUsecase(repository: sl<ReviewRepository>()),
  ); // ADD REVIEW COMMENT

  sl.registerLazySingleton<EditReviewCommentUsecase>(
    () => EditReviewCommentUsecase(repository: sl<ReviewRepository>()),
  ); // EDIT REVIEW COMMENT

  sl.registerLazySingleton<DeleteReviewCommentUsecase>(
    () => DeleteReviewCommentUsecase(repository: sl<ReviewRepository>()),
  ); // EDIT REVIEW COMMENT

  // REVIEW - PRESENTATION(WIDGET)
  sl.registerFactory<ReviewCubit>(
    () => ReviewCubit(
      getMyReviewsUsecase: sl<GetMyReviewsUsecase>(),
      getUserReviewsUsecase: sl<GetUserReviewsUsecase>(),
      getFeedReviewsUsecase: sl<GetFeedReviewsUsecase>(),
      getCommunityReviewsUsecase: sl<GetCommunityReviewsUsecase>(),
      addReviewUsecase: sl<AddReviewUsecase>(),
      editReviewUsecase: sl<EditReviewUsecase>(),
      deleteReviewUsecase: sl<DeleteReviewUsecase>(),
      shareReviewUsecase: sl<ShareReviewUsecase>(),
      toggleReviewLikeUsecase: sl<ToggleReviewLikeUsecase>(),
    ),
  );

  // REVIEW COMMENTS - PRESENTATION
  sl.registerFactory<ReviewCommentsCubit>(
    () => ReviewCommentsCubit(
      getAllReviewCommentsUsecase: sl<GetAllReviewCommentsUsecase>(),
      addReviewCommentUsecase: sl<AddReviewCommentUsecase>(),
      editReviewCommentUsecase: sl<EditReviewCommentUsecase>(),
      deleteReviewCommentUsecase: sl<DeleteReviewCommentUsecase>(),
    ),
  );

  // MOVIES

  // MOVIES - DATASOURCE
  sl.registerLazySingleton<MovieCatalogRemoteDataSource>(
    () => MovieCatalogRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  // MOVIES - REPOSITORY
  sl.registerLazySingleton<MovieCatalogRepository>(
    () => MovieCatalogRepositoryImpl(
      remoteDataSource: sl<MovieCatalogRemoteDataSource>(),
    ),
  );

  // MOVIES - USE CASES
  sl.registerLazySingleton<GetTrendingMoviesUsecase>(
    () => GetTrendingMoviesUsecase(repository: sl<MovieCatalogRepository>()),
  );

  sl.registerLazySingleton<GetTopRatedMoviesUsecase>(
    () => GetTopRatedMoviesUsecase(repository: sl<MovieCatalogRepository>()),
  );

  // MOVIE DETAILS - USE CASES
  sl.registerLazySingleton<UpdateProfileCoverUsecase>(
    () => UpdateProfileCoverUsecase(repository: sl<MovieCatalogRepository>()),
  );

  // MOVIE DETAILS (GET MOVIE BY ID) - USE CASES
  sl.registerLazySingleton<GetMovieByIdUsecase>(
    () => GetMovieByIdUsecase(repository: sl<MovieCatalogRepository>()),
  );

  // MOVIES - PRESENTATION(WIDGET)
  sl.registerFactory<MoviesCubit>(
    () => MoviesCubit(
      getTrendingMoviesUsecase: sl<GetTrendingMoviesUsecase>(),
      getTopRatedMoviesUsecase: sl<GetTopRatedMoviesUsecase>(),
    ),
  );

  // MOVIE DETAILS - PRESENTATION
  sl.registerFactory<MovieDetailsCubit>(
    () => MovieDetailsCubit(
      updateProfileCoverUsecase: sl<UpdateProfileCoverUsecase>(),
      getMovieByIdUsecase: sl<GetMovieByIdUsecase>(),
      getMovieHistoryUsecase: sl<GetMovieHistoryUsecase>(),
      isMovieWatchlistedUsecase: sl<GetIsInWatchlistUsecase>(),
      addWatchedMovieUsecase: sl<AddWatchedMovieUsecase>(),
      removeMovieFromHistoryUsecase: sl<RemoveMovieFromHistoryUsecase>(),
      addMovieToWatchlistUsecase: sl<AddMovieToWatchlistUsecase>(),
      removeMovieFromWatchlistUsecase: sl<RemoveMovieFromWatchlistUsecase>(),
      updateMovieRatingUsecase: sl<UpdateMovieRatingUsecase>(),
    ),
  );

  // SEARCH - USE CASES
  sl.registerLazySingleton<GetSearchMovieResultsUsecase>(
    () =>
        GetSearchMovieResultsUsecase(repository: sl<MovieCatalogRepository>()),
  );

  // SEARCH - PRESENTATION
  sl.registerFactory<SearchCubit>(
    () => SearchCubit(
      getSearchMovieResultsUsecase: sl<GetSearchMovieResultsUsecase>(),
    ),
  );

  // WATCHLIST

  // WATCHLIST - DATASOURCE
  sl.registerLazySingleton<WatchlistRemoteDataSource>(
    () => WatchlistRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  // WATCHLIST - REPOSITORY
  sl.registerLazySingleton<WatchlistRepository>(
    () => WatchlistRepositoryImpl(
      remoteDataSource: sl<WatchlistRemoteDataSource>(),
    ),
  );

  // WATCHLIST - USE CASES
  sl.registerLazySingleton<GetWatchlistUsecase>(
    () => GetWatchlistUsecase(repository: sl<WatchlistRepository>()),
  );

  sl.registerLazySingleton<GetIsInWatchlistUsecase>(
    () => GetIsInWatchlistUsecase(repository: sl<WatchlistRepository>()),
  ); // IS IN WATCHLIST

  sl.registerSingleton<AddMovieToWatchlistUsecase>(
    AddMovieToWatchlistUsecase(repository: sl<WatchlistRepository>()),
  ); // ADD MOVIE TO WATCHLIST

  sl.registerSingleton<RemoveMovieFromWatchlistUsecase>(
    RemoveMovieFromWatchlistUsecase(repository: sl<WatchlistRepository>()),
  ); // REMOVE MOVIE FROM WATCHLIST

  // WATCHLIST - PRESENTATION
  sl.registerFactory<WatchlistCubit>(
    () => WatchlistCubit(getWatchlistUsecase: sl<GetWatchlistUsecase>()),
  );

  // HISTORY

  // HISTORY - DATASOURCE
  sl.registerLazySingleton<HistoryRemoteDataSource>(
    () => HistoryRemoteDataSourceImpl(apiClient: sl<ApiClient>()),
  );

  // HISTORY - REPOSITORY
  sl.registerLazySingleton<HistoryRepository>(
    () =>
        HistoryRepositoryImpl(remoteDataSource: sl<HistoryRemoteDataSource>()),
  );

  // HISTORY - USE CASES
  sl.registerLazySingleton<GetHistoryUsecase>(
    () => GetHistoryUsecase(repository: sl<HistoryRepository>()),
  );

  sl.registerLazySingleton<UpdateMovieRatingUsecase>(
    () => UpdateMovieRatingUsecase(repository: sl<HistoryRepository>()),
  ); // UPDATE MOVIE RATING

  sl.registerLazySingleton<GetMovieHistoryUsecase>(
    () => GetMovieHistoryUsecase(repository: sl<HistoryRepository>()),
  ); // GET MOVIE HISTORY

  sl.registerSingleton<AddWatchedMovieUsecase>(
    AddWatchedMovieUsecase(repository: sl<HistoryRepository>()),
  ); // ADD MOVIE TO HISTORY

  sl.registerSingleton<RemoveMovieFromHistoryUsecase>(
    RemoveMovieFromHistoryUsecase(repository: sl<HistoryRepository>()),
  ); // REMOVE MOVIE FROM HISTORY

  // HISTORY - PRESENTATION
  sl.registerFactory<HistoryCubit>(
    () => HistoryCubit(getHistoryUsecase: sl<GetHistoryUsecase>()),
  );
}
