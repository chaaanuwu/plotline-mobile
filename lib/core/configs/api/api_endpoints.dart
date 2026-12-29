import 'package:plotline_mobile/core/configs/api/api_config.dart';

class ApiEndpoints {
  static final String baseUrl = ApiConfig.plotlineApiBaseUrl;

  // AUTH
  static final String signinUrl = "$baseUrl/auth/sign-in";
  static final String signupUrl = "$baseUrl/auth/sign-up";

  // MOVIES
  static final String trendingMovies = "$baseUrl/tmdb/trending";
  static final String topRatedMovies = "$baseUrl/tmdb/top-rated";
  static String searchMovies(String title) =>
      "$baseUrl/movies/search?q=${Uri.encodeQueryComponent(title.trim())}"; // Search movie by title
  static String getMovieById(String id) =>
      "$baseUrl/movies/$id"; // Get movie by id

  static String updateMovieRating(String movieId) =>
      "$baseUrl/history/movie/$movieId"; // Update movie rating

  // PROFILE
  // CURRENT USER
  static String userMeProfile = "$baseUrl/profile/me";
  // USER
  static String userProfile(String userId) {
    return "$baseUrl/user/$userId";
  }

  // WATCHLIST
  static String watchlist([String? userId]) {
    return userId == null ? "$baseUrl/watchlist" : "$baseUrl/watchlist/$userId";
  }

  static String isWatchlisted(String movieId) =>
      "$baseUrl/watchlist/movie/$movieId"; // Check if movie is watchlisted

  static String addMovieToWatchlist() =>
      "$baseUrl/watchlist/"; // Add movie to watchlist

  static String removeMovieFromWatchlist(String movieId) =>
      "$baseUrl/watchlist/movie/$movieId"; // Remove movie from watchlist

  // HISTORY
  static String history([String? userId]) {
    return userId == null ? "$baseUrl/history" : "$baseUrl/history/$userId";
  }

  static String isWatched(String movieId) =>
      "$baseUrl/history/movie/$movieId"; // Check if movie is in history

  static String addWatchedMovie() =>
      "$baseUrl/history/"; // Add movie to history

  static String removeWatchedMovie(String movieId) =>
      "$baseUrl/history/movie/$movieId"; // Remove movie from history

  // EDIT - PROFILE
  static final String editProfile = "$baseUrl/user/me/edit";

  //REVIEWS
  // FEED
  static final String feedReviews = "$baseUrl/feed";
  // ME
  static final String myReviews = "$baseUrl/reviews";
  // USER
  static String userReviews(String userId) => "$baseUrl/users/$userId/reviews";
  // COMMUNITY
  static String movieReviews(String movieId) => "$baseUrl/$movieId/reviews";

  static String toggleLikeReview(String reviewId) =>
      "$baseUrl/reviews/$reviewId"; // TOGGLE LIKE REVIEW

  // ADD REVIEW
  static String addReview(String movieId) => "$baseUrl/$movieId/review";

  static String editReview(String movieId) =>
      "$baseUrl/$movieId/review"; // EDIT REVIEW

  static String deleteReview(String movieId) =>
      "$baseUrl/$movieId/review"; // DELETE REVIEW

  static String shareReview(String reviewId) =>
      "$baseUrl/reviews/$reviewId/mobile/share"; // SHARE REVIEW

  // REVIEW COMMENTS
  static String getAllReviewComments(String reviewId) =>
      "$baseUrl/$reviewId/comments"; // GET ALL REVIEW COMMENTS

  static String addReviewComment(String reviewId) =>
      "$baseUrl/$reviewId/comments"; // ADD REVIEW COMMENT

  static String editReviewComment(String reviewId, String commentId) =>
      "$baseUrl/$reviewId/comments/$commentId"; // EDIT REVIEW COMMENT

  static String deleteReviewComment(String reviewId, String commentId) =>
      "$baseUrl/$reviewId/comments/$commentId"; // DELETE REVIEW COMMENT
}
