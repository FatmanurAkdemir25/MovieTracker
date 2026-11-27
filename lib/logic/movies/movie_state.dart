import 'package:equatable/equatable.dart';
import '../../data/models/movie.dart';
import '../../data/models/genre.dart';

enum MovieStatus { initial, loading, success, error }

class MovieState extends Equatable {
  final MovieStatus status;
  final List<Movie> trendingMovies;
  final List<Movie> nowPlayingMovies;
  final List<Movie> popularMovies;
  final List<Movie> topRatedMovies;
  final List<Genre> genres;
  final int? selectedGenreId;
  final String? errorMessage;
  final int currentTrendingPage;
  final bool hasReachedMax;

  const MovieState({
    this.status = MovieStatus.initial,
    this.trendingMovies = const [],
    this.nowPlayingMovies = const [],
    this.popularMovies = const [],
    this.topRatedMovies = const [],
    this.genres = const [],
    this.selectedGenreId,
    this.errorMessage,
    this.currentTrendingPage = 1,
    this.hasReachedMax = false,
  });

  MovieState copyWith({
    MovieStatus? status,
    List<Movie>? trendingMovies,
    List<Movie>? nowPlayingMovies,
    List<Movie>? popularMovies,
    List<Movie>? topRatedMovies,
    List<Genre>? genres,
    int? selectedGenreId,
    bool clearSelectedGenre = false,
    String? errorMessage,
    int? currentTrendingPage,
    bool? hasReachedMax,
  }) {
    return MovieState(
      status: status ?? this.status,
      trendingMovies: trendingMovies ?? this.trendingMovies,
      nowPlayingMovies: nowPlayingMovies ?? this.nowPlayingMovies,
      popularMovies: popularMovies ?? this.popularMovies,
      topRatedMovies: topRatedMovies ?? this.topRatedMovies,
      genres: genres ?? this.genres,
      selectedGenreId: clearSelectedGenre ? null : (selectedGenreId ?? this.selectedGenreId),
      errorMessage: errorMessage,
      currentTrendingPage: currentTrendingPage ?? this.currentTrendingPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
    );
  }

  @override
  List<Object?> get props => [
        status,
        trendingMovies,
        nowPlayingMovies,
        popularMovies,
        topRatedMovies,
        genres,
        selectedGenreId,
        errorMessage,
        currentTrendingPage,
        hasReachedMax,
      ];
}
