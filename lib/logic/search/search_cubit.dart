import 'dart:async';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/movie.dart';
import '../../data/datasources/local/local_storage_service.dart';
import '../../data/repositories/movie_repository.dart';

enum SearchStatus { initial, loading, success, empty, error }

class SearchState extends Equatable {
  final SearchStatus status;
  final List<Movie> searchResults;
  final List<String> searchHistory;
  final String? errorMessage;
  final String query;

  const SearchState({
    this.status = SearchStatus.initial,
    this.searchResults = const [],
    this.searchHistory = const [],
    this.errorMessage,
    this.query = '',
  });

  SearchState copyWith({
    SearchStatus? status,
    List<Movie>? searchResults,
    List<String>? searchHistory,
    String? errorMessage,
    String? query,
  }) {
    return SearchState(
      status: status ?? this.status,
      searchResults: searchResults ?? this.searchResults,
      searchHistory: searchHistory ?? this.searchHistory,
      errorMessage: errorMessage,
      query: query ?? this.query,
    );
  }

  @override
  List<Object?> get props => [status, searchResults, searchHistory, errorMessage, query];
}

class SearchCubit extends Cubit<SearchState> {
  final MovieRepository _movieRepository;
  final LocalStorageService _localStorageService;
  Timer? _debounceTimer;

  SearchCubit(this._movieRepository, this._localStorageService)
      : super(SearchState(searchHistory: _localStorageService.getSearchHistory()));

  void onQueryChanged(String query) {
    _debounceTimer?.cancel();

    if (query.trim().isEmpty) {
      emit(state.copyWith(
        status: SearchStatus.initial,
        searchResults: [],
        query: '',
        searchHistory: _localStorageService.getSearchHistory(),
      ));
      return;
    }

    emit(state.copyWith(query: query));

    // 500ms Debounce mekanizması
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      performSearch(query);
    });
  }

  Future<void> performSearch(String query) async {
    final cleanQuery = query.trim();
    if (cleanQuery.isEmpty) return;

    emit(state.copyWith(status: SearchStatus.loading, query: cleanQuery));

    try {
      await _localStorageService.addSearchQuery(cleanQuery);
      final results = await _movieRepository.searchMovies(cleanQuery);

      if (results.isEmpty) {
        emit(state.copyWith(
          status: SearchStatus.empty,
          searchResults: [],
          searchHistory: _localStorageService.getSearchHistory(),
        ));
      } else {
        emit(state.copyWith(
          status: SearchStatus.success,
          searchResults: results,
          searchHistory: _localStorageService.getSearchHistory(),
        ));
      }
    } catch (e) {
      emit(state.copyWith(
        status: SearchStatus.error,
        errorMessage: 'Arama yapılırken bir hata oluştu: ${e.toString()}',
      ));
    }
  }

  Future<void> clearHistory() async {
    await _localStorageService.clearSearchHistory();
    emit(state.copyWith(searchHistory: []));
  }

  @override
  Future<void> close() {
    _debounceTimer?.cancel();
    return super.close();
  }
}
