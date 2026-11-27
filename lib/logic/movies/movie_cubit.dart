import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/repositories/movie_repository.dart';
import 'movie_state.dart';

class MovieCubit extends Cubit<MovieState> {
  final MovieRepository _movieRepository;

  MovieCubit(this._movieRepository) : super(const MovieState());

  Future<void> loadInitialMovies() async {
    emit(state.copyWith(status: MovieStatus.loading));
    try {
      final results = await Future.wait([
        _movieRepository.getTrendingMovies(page: 1),
        _movieRepository.getNowPlayingMovies(page: 1),
        _movieRepository.getPopularMovies(page: 1),
        _movieRepository.getTopRatedMovies(page: 1),
        _movieRepository.getGenres(),
      ]);

      emit(state.copyWith(
        status: MovieStatus.success,
        trendingMovies: results[0] as dynamic,
        nowPlayingMovies: results[1] as dynamic,
        popularMovies: results[2] as dynamic,
        topRatedMovies: results[3] as dynamic,
        genres: results[4] as dynamic,
        currentTrendingPage: 1,
        hasReachedMax: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        status: MovieStatus.error,
        errorMessage: 'Filmler yüklenirken bir hata oluştu: ${e.toString()}',
      ));
    }
  }

  Future<void> loadMoreTrending() async {
    if (state.hasReachedMax || state.status == MovieStatus.loading) return;

    try {
      final nextPage = state.currentTrendingPage + 1;
      final newMovies = await _movieRepository.getTrendingMovies(page: nextPage);

      if (newMovies.isEmpty) {
        emit(state.copyWith(hasReachedMax: true));
      } else {
        emit(state.copyWith(
          trendingMovies: [...state.trendingMovies, ...newMovies],
          currentTrendingPage: nextPage,
        ));
      }
    } catch (_) {
      // Sessizce geç veya state korunsun
    }
  }

  void filterByGenre(int? genreId) {
    if (state.selectedGenreId == genreId) {
      emit(state.copyWith(clearSelectedGenre: true));
    } else {
      emit(state.copyWith(selectedGenreId: genreId));
    }
  }
}
