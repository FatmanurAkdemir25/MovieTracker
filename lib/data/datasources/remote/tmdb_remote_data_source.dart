import 'package:dio/dio.dart';
import '../../../core/constants/api_constants.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_exception.dart';
import '../../models/movie.dart';
import '../../models/movie_detail.dart';
import '../../models/genre.dart';
import '../../models/cast.dart';
import 'tmdb_mock_data.dart';

class TmdbRemoteDataSource {
  final ApiClient _client;

  TmdbRemoteDataSource(this._client);

  Future<List<Movie>> getTrendingMovies({int page = 1}) async {
    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.mockMovies;
    }

    try {
      final response = await _client.get(
        ApiConstants.trendingMovies,
        queryParameters: {'page': page},
      );
      final results = response.data['results'] as List<dynamic>? ?? [];
      return results.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      // API Key hatalıysa mock veriye düşerek uygulamanın çalışmasını sağla
      if (e.response?.statusCode == 401) {
        return TmdbMockData.mockMovies;
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return TmdbMockData.mockMovies;
    }
  }

  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.mockMovies.reversed.toList();
    }

    try {
      final response = await _client.get(
        ApiConstants.popularMovies,
        queryParameters: {'page': page},
      );
      final results = response.data['results'] as List<dynamic>? ?? [];
      return results.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return TmdbMockData.mockMovies.reversed.toList();
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return TmdbMockData.mockMovies.reversed.toList();
    }
  }

  Future<List<Movie>> getNowPlayingMovies({int page = 1}) async {
    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.mockMovies;
    }

    try {
      final response = await _client.get(
        ApiConstants.nowPlayingMovies,
        queryParameters: {'page': page},
      );
      final results = response.data['results'] as List<dynamic>? ?? [];
      return results.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return TmdbMockData.mockMovies;
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return TmdbMockData.mockMovies;
    }
  }

  Future<List<Movie>> getTopRatedMovies({int page = 1}) async {
    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.mockMovies;
    }

    try {
      final response = await _client.get(
        ApiConstants.topRatedMovies,
        queryParameters: {'page': page},
      );
      final results = response.data['results'] as List<dynamic>? ?? [];
      return results.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return TmdbMockData.mockMovies;
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return TmdbMockData.mockMovies;
    }
  }

  Future<MovieDetail> getMovieDetails(int movieId) async {
    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.getMockDetail(movieId);
    }

    try {
      final response = await _client.get(
        '${ApiConstants.movieDetails}/$movieId',
        queryParameters: {
          'append_to_response': 'videos,credits',
        },
      );
      final data = response.data as Map<String, dynamic>;

      // Fragman anahtarını ayıkla
      String? trailerKey;
      final videos = data['videos']?['results'] as List<dynamic>?;
      if (videos != null) {
        final trailer = videos.firstWhere(
          (v) => v['site'] == 'YouTube' && v['type'] == 'Trailer',
          orElse: () => videos.isNotEmpty ? videos.first : null,
        );
        if (trailer != null) {
          trailerKey = trailer['key'] as String?;
        }
      }

      // Oyuncu kadrosunu ayıkla
      final castList = <Cast>[];
      final rawCast = data['credits']?['cast'] as List<dynamic>?;
      if (rawCast != null) {
        for (var item in rawCast.take(15)) {
          castList.add(Cast.fromJson(item as Map<String, dynamic>));
        }
      }

      final genresList = (data['genres'] as List<dynamic>? ?? [])
          .map((e) => Genre.fromJson(e as Map<String, dynamic>))
          .toList();

      return MovieDetail(
        id: data['id'] as int,
        title: data['title'] as String? ?? 'İsimsiz Film',
        overview: data['overview'] as String?,
        posterPath: data['poster_path'] as String?,
        backdropPath: data['backdrop_path'] as String?,
        releaseDate: data['release_date'] as String?,
        voteAverage: (data['vote_average'] as num?)?.toDouble() ?? 0.0,
        voteCount: data['vote_count'] as int? ?? 0,
        runtime: data['runtime'] as int?,
        tagline: data['tagline'] as String?,
        genres: genresList,
        trailerKey: trailerKey,
        cast: castList,
      );
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return TmdbMockData.getMockDetail(movieId);
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return TmdbMockData.getMockDetail(movieId);
    }
  }

  Future<List<Movie>> searchMovies(String query, {int page = 1}) async {
    if (query.trim().isEmpty) return [];

    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.mockMovies
          .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
          .toList();
    }

    try {
      final response = await _client.get(
        ApiConstants.searchMovie,
        queryParameters: {
          'query': query,
          'page': page,
        },
      );
      final results = response.data['results'] as List<dynamic>? ?? [];
      return results.map((e) => Movie.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return TmdbMockData.mockMovies
            .where((m) => m.title.toLowerCase().contains(query.toLowerCase()))
            .toList();
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return [];
    }
  }

  Future<List<Genre>> getGenres() async {
    if (!ApiConstants.hasValidApiKey) {
      return TmdbMockData.mockGenres;
    }

    try {
      final response = await _client.get(ApiConstants.genreMovieList);
      final genres = response.data['genres'] as List<dynamic>? ?? [];
      return genres.map((e) => Genre.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      if (e.response?.statusCode == 401) {
        return TmdbMockData.mockGenres;
      }
      throw ApiException.fromDioException(e);
    } catch (_) {
      return TmdbMockData.mockGenres;
    }
  }
}
