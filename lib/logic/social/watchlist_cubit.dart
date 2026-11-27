import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/movie.dart';
import '../../data/repositories/social_repository.dart';

class WatchlistState {
  final Set<int> watchlistIds;
  final Set<int> watchedIds;
  final bool isLoading;

  const WatchlistState({
    this.watchlistIds = const {},
    this.watchedIds = const {},
    this.isLoading = false,
  });

  WatchlistState copyWith({
    Set<int>? watchlistIds,
    Set<int>? watchedIds,
    bool? isLoading,
  }) {
    return WatchlistState(
      watchlistIds: watchlistIds ?? this.watchlistIds,
      watchedIds: watchedIds ?? this.watchedIds,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class WatchlistCubit extends Cubit<WatchlistState> {
  final SocialRepository _socialRepository;
  StreamSubscription? _watchlistSub;
  StreamSubscription? _watchedSub;
  String _currentUserId = 'guest';

  WatchlistCubit(this._socialRepository) : super(const WatchlistState());

  void initUser(String userId) {
    _currentUserId = userId.isEmpty ? 'guest' : userId;
    _watchlistSub?.cancel();
    _watchedSub?.cancel();

    _watchlistSub = _socialRepository.getWatchlistMovieIds(_currentUserId).listen((ids) {
      emit(state.copyWith(watchlistIds: ids.toSet()));
    });

    _watchedSub = _socialRepository.getWatchedMovieIds(_currentUserId).listen((ids) {
      emit(state.copyWith(watchedIds: ids.toSet()));
    });
  }

  Future<void> toggleWatchlist(Movie movie) async {
    if (state.watchlistIds.contains(movie.id)) {
      await _socialRepository.removeFromWatchlist(_currentUserId, movie.id);
      final newSet = Set<int>.from(state.watchlistIds)..remove(movie.id);
      emit(state.copyWith(watchlistIds: newSet));
    } else {
      await _socialRepository.addToWatchlist(_currentUserId, movie);
      final newSet = Set<int>.from(state.watchlistIds)..add(movie.id);
      emit(state.copyWith(watchlistIds: newSet));
    }
  }

  Future<void> toggleWatched(Movie movie, {double? userRating}) async {
    if (state.watchedIds.contains(movie.id)) {
      await _socialRepository.removeFromWatched(_currentUserId, movie.id);
      final newSet = Set<int>.from(state.watchedIds)..remove(movie.id);
      emit(state.copyWith(watchedIds: newSet));
    } else {
      await _socialRepository.addToWatched(_currentUserId, movie, userRating: userRating);
      final newSet = Set<int>.from(state.watchedIds)..add(movie.id);
      emit(state.copyWith(watchedIds: newSet));
    }
  }

  @override
  Future<void> close() {
    _watchlistSub?.cancel();
    _watchedSub?.cancel();
    return super.close();
  }
}
