import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/review.dart';
import '../../data/repositories/social_repository.dart';

class ReviewState {
  final List<Review> reviews;
  final bool isLoading;
  final String? errorMessage;
  final bool isSubmitting;

  const ReviewState({
    this.reviews = const [],
    this.isLoading = false,
    this.errorMessage,
    this.isSubmitting = false,
  });

  ReviewState copyWith({
    List<Review>? reviews,
    bool? isLoading,
    String? errorMessage,
    bool? isSubmitting,
  }) {
    return ReviewState(
      reviews: reviews ?? this.reviews,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class ReviewCubit extends Cubit<ReviewState> {
  final SocialRepository _socialRepository;
  StreamSubscription? _reviewSub;

  ReviewCubit(this._socialRepository) : super(const ReviewState());

  void loadReviews(int movieId) {
    emit(state.copyWith(isLoading: true));
    _reviewSub?.cancel();
    _reviewSub = _socialRepository.getMovieReviews(movieId).listen((reviews) {
      emit(state.copyWith(
        reviews: reviews,
        isLoading: false,
      ));
    }, onError: (e) {
      emit(state.copyWith(
        isLoading: false,
        errorMessage: 'İncelemeler yüklenirken hata oluştu: ${e.toString()}',
      ));
    });
  }

  Future<bool> addReview(Review review) async {
    emit(state.copyWith(isSubmitting: true));
    try {
      await _socialRepository.saveReview(review);
      // Yerel listeyi de anlık güncelle
      final updated = List<Review>.from(state.reviews)
        ..removeWhere((r) => r.reviewId == review.reviewId)
        ..insert(0, review);
      emit(state.copyWith(reviews: updated, isSubmitting: false));
      return true;
    } catch (e) {
      emit(state.copyWith(
        isSubmitting: false,
        errorMessage: 'İnceleme kaydedilemedi: ${e.toString()}',
      ));
      return false;
    }
  }

  Future<void> deleteReview(String reviewId) async {
    try {
      await _socialRepository.deleteReview(reviewId);
      final updated = state.reviews.where((r) => r.reviewId != reviewId).toList();
      emit(state.copyWith(reviews: updated));
    } catch (_) {}
  }

  @override
  Future<void> close() {
    _reviewSub?.cancel();
    return super.close();
  }
}
