import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import '../../models/review.dart';
import '../../models/user_profile.dart';
import '../../models/movie.dart';
import '../local/local_storage_service.dart';

class FirestoreDataSource {
  final LocalStorageService _localStorage;
  FirebaseFirestore? _firestore;

  FirestoreDataSource(this._localStorage) {
    if (Firebase.apps.isNotEmpty) {
      _firestore = FirebaseFirestore.instance;
    }
  }

  bool get _isFirebaseActive => _firestore != null && Firebase.apps.isNotEmpty;

  // --- Watchlist ---
  Stream<List<int>> getWatchlistMovieIds(String userId) {
    if (!_isFirebaseActive || userId.isEmpty) {
      return Stream.value(_localStorage.getWatchlistIds().toList());
    }

    return _firestore!
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => int.parse(doc.id)).toList());
  }

  Future<void> addToWatchlist(String userId, Movie movie) async {
    await _localStorage.toggleWatchlist(movie.id);
    if (!_isFirebaseActive || userId.isEmpty) return;

    await _firestore!
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movie.id.toString())
        .set({
      'movieId': movie.id,
      'title': movie.title,
      'posterPath': movie.posterPath,
      'addedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromWatchlist(String userId, int movieId) async {
    await _localStorage.toggleWatchlist(movieId);
    if (!_isFirebaseActive || userId.isEmpty) return;

    await _firestore!
        .collection('users')
        .doc(userId)
        .collection('watchlist')
        .doc(movieId.toString())
        .delete();
  }

  // --- Watched ---
  Stream<List<int>> getWatchedMovieIds(String userId) {
    if (!_isFirebaseActive || userId.isEmpty) {
      return Stream.value(_localStorage.getWatchedIds().toList());
    }

    return _firestore!
        .collection('users')
        .doc(userId)
        .collection('watched')
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => int.parse(doc.id)).toList());
  }

  Future<void> addToWatched(String userId, Movie movie, {double? userRating}) async {
    await _localStorage.toggleWatched(movie.id);
    if (!_isFirebaseActive || userId.isEmpty) return;

    await _firestore!
        .collection('users')
        .doc(userId)
        .collection('watched')
        .doc(movie.id.toString())
        .set({
      'movieId': movie.id,
      'title': movie.title,
      'posterPath': movie.posterPath,
      'userRating': userRating,
      'watchedAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> removeFromWatched(String userId, int movieId) async {
    await _localStorage.toggleWatched(movieId);
    if (!_isFirebaseActive || userId.isEmpty) return;

    await _firestore!
        .collection('users')
        .doc(userId)
        .collection('watched')
        .doc(movieId.toString())
        .delete();
  }

  // --- Reviews (Koleksiyon: reviews/{reviewId} where reviewId = {movieId}_{userId}) ---
  Stream<List<Review>> getMovieReviews(int movieId) {
    if (!_isFirebaseActive) {
      // Mock / Offline reviews
      return Stream.value([
        Review(
          reviewId: '${movieId}_demo',
          movieId: movieId,
          movieTitle: 'Film',
          userId: 'user1',
          userName: 'SinemaSever',
          rating: 4.5,
          comment: 'Görsel efektler ve müzikler tek kelimeyle harikaydı, kesinlikle izlenmeli.',
          createdAt: DateTime.now().subtract(const Duration(days: 2)).toIso8601String(),
        ),
      ]);
    }

    return _firestore!
        .collection('reviews')
        .where('movieId', isEqualTo: movieId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) => snapshot.docs.map((doc) => Review.fromJson(doc.data())).toList());
  }

  Future<void> saveReview(Review review) async {
    if (!_isFirebaseActive) return;

    final reviewId = '${review.movieId}_${review.userId}';
    await _firestore!.collection('reviews').doc(reviewId).set(review.toJson());
  }

  Future<void> deleteReview(String reviewId) async {
    if (!_isFirebaseActive) return;
    await _firestore!.collection('reviews').doc(reviewId).delete();
  }

  // --- User Profile ---
  Future<UserProfile?> getUserProfile(String userId) async {
    if (!_isFirebaseActive || userId.isEmpty) {
      return UserProfile(
        userId: userId.isEmpty ? 'guest' : userId,
        email: 'demo@movietracker.com',
        displayName: 'Film Tutkunu',
        createdAt: DateTime.now().toIso8601String(),
      );
    }

    final doc = await _firestore!.collection('users').doc(userId).get();
    if (!doc.exists || doc.data() == null) return null;
    return UserProfile.fromJson(doc.data()!);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    if (!_isFirebaseActive) return;
    await _firestore!.collection('users').doc(profile.userId).set(profile.toJson());
  }
}
