import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/data/models/review.dart';
import 'package:movie_tracker/data/datasources/remote/firestore_data_source.dart';

class SocialRepository {
  final FirestoreDataSource _firestoreDataSource;

  SocialRepository(this._firestoreDataSource);

  Stream<List<int>> getWatchlistMovieIds(String userId) {
    return _firestoreDataSource.getWatchlistMovieIds(userId);
  }

  Future<void> addToWatchlist(String userId, Movie movie) {
    return _firestoreDataSource.addToWatchlist(userId, movie);
  }

  Future<void> removeFromWatchlist(String userId, int movieId) {
    return _firestoreDataSource.removeFromWatchlist(userId, movieId);
  }

  Stream<List<int>> getWatchedMovieIds(String userId) {
    return _firestoreDataSource.getWatchedMovieIds(userId);
  }

  Future<void> addToWatched(String userId, Movie movie, {double? userRating}) {
    return _firestoreDataSource.addToWatched(userId, movie, userRating: userRating);
  }

  Future<void> removeFromWatched(String userId, int movieId) {
    return _firestoreDataSource.removeFromWatched(userId, movieId);
  }

  Stream<List<Review>> getMovieReviews(int movieId) {
    return _firestoreDataSource.getMovieReviews(movieId);
  }

  Future<void> saveReview(Review review) {
    return _firestoreDataSource.saveReview(review);
  }

  Future<void> deleteReview(String reviewId) {
    return _firestoreDataSource.deleteReview(reviewId);
  }
}
