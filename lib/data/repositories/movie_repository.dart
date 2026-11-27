import 'package:movie_tracker/data/models/movie.dart';
import 'package:movie_tracker/data/models/movie_detail.dart';
import 'package:movie_tracker/data/models/genre.dart';
import 'package:movie_tracker/data/datasources/remote/tmdb_remote_data_source.dart';

class MovieRepository {
  final TmdbRemoteDataSource _remoteDataSource;

  MovieRepository(this._remoteDataSource);

  Future<List<Movie>> getTrendingMovies({int page = 1}) {
    return _remoteDataSource.getTrendingMovies(page: page);
  }

  Future<List<Movie>> getPopularMovies({int page = 1}) {
    return _remoteDataSource.getPopularMovies(page: page);
  }

  Future<List<Movie>> getNowPlayingMovies({int page = 1}) {
    return _remoteDataSource.getNowPlayingMovies(page: page);
  }

  Future<List<Movie>> getTopRatedMovies({int page = 1}) {
    return _remoteDataSource.getTopRatedMovies(page: page);
  }

  Future<MovieDetail> getMovieDetails(int movieId) {
    return _remoteDataSource.getMovieDetails(movieId);
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) {
    return _remoteDataSource.searchMovies(query, page: page);
  }

  Future<List<Genre>> getGenres() {
    return _remoteDataSource.getGenres();
  }
}
