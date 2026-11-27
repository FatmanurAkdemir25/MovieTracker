import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../constants/api_constants.dart';

class ApiInterceptors extends QueuedInterceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    // TMDB default query params
    options.queryParameters.putIfAbsent('language', () => ApiConstants.defaultLanguage);

    // Auth Header or Query Param
    if (ApiConstants.readAccessToken.isNotEmpty &&
        ApiConstants.readAccessToken != 'your_tmdb_read_access_token_here') {
      options.headers['Authorization'] = 'Bearer ${ApiConstants.readAccessToken}';
    } else if (ApiConstants.apiKey.isNotEmpty &&
        ApiConstants.apiKey != 'your_tmdb_api_key_here') {
      options.queryParameters.putIfAbsent('api_key', () => ApiConstants.apiKey);
    }

    if (kDebugMode) {
      debugPrint('--> ${options.method} ${options.uri}');
      debugPrint('Headers: ${options.headers.keys}');
    }

    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('<-- ${response.statusCode} ${response.requestOptions.uri}');
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (kDebugMode) {
      debugPrint('<-- ERROR ${err.response?.statusCode} ${err.requestOptions.uri}');
      debugPrint('Message: ${err.message}');
    }
    handler.next(err);
  }
}
