import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  ApiConstants._();

  static String get apiKey => dotenv.env['TMDB_API_KEY'] ?? '';
  static String get readAccessToken => dotenv.env['TMDB_READ_ACCESS_TOKEN'] ?? '';
  static String get baseUrl => dotenv.env['TMDB_BASE_URL'] ?? 'https://api.themoviedb.org/3';
  static String get imageBaseUrl => dotenv.env['TMDB_IMAGE_BASE_URL'] ?? 'https://image.tmdb.org/t/p/w500';
  static String get originalImageBaseUrl => dotenv.env['TMDB_ORIGINAL_IMAGE_BASE_URL'] ?? 'https://image.tmdb.org/t/p/original';

  static const String defaultLanguage = 'tr-TR';
  static const int connectTimeout = 15000;
  static const int receiveTimeout = 15000;

  // TMDB Endpoints
  static const String trendingMovies = '/trending/movie/day';
  static const String popularMovies = '/movie/popular';
  static const String nowPlayingMovies = '/movie/now_playing';
  static const String topRatedMovies = '/movie/top_rated';
  static const String movieDetails = '/movie';
  static const String searchMovie = '/search/movie';
  static const String genreMovieList = '/genre/movie/list';

  static bool get hasValidApiKey {
    final key = apiKey;
    return key.isNotEmpty && key != 'your_tmdb_api_key_here';
  }
}
