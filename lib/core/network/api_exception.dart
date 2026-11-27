import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  final String? code;

  ApiException({
    required this.message,
    this.statusCode,
    this.code,
  });

  factory ApiException.fromDioException(DioException dioException) {
    switch (dioException.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return ApiException(
          message: 'Bağlantı zaman aşımına uğradı. Lütfen internet bağlantınızı kontrol edin.',
          code: 'TIMEOUT',
        );
      case DioExceptionType.badResponse:
        final status = dioException.response?.statusCode;
        switch (status) {
          case 401:
            return ApiException(
              message: 'Geçersiz API Anahtarı. Lütfen .env dosyasındaki TMDB API anahtarınızı kontrol edin.',
              statusCode: status,
              code: 'UNAUTHORIZED',
            );
          case 404:
            return ApiException(
              message: 'İstenen film veya içerik bulunamadı.',
              statusCode: status,
              code: 'NOT_FOUND',
            );
          case 429:
            return ApiException(
              message: 'Çok fazla istek yapıldı. Lütfen biraz bekleyip tekrar deneyin.',
              statusCode: status,
              code: 'RATE_LIMIT',
            );
          case 500:
          case 502:
          case 503:
            return ApiException(
              message: 'TMDB sunucularında bir sorun var. Lütfen daha sonra tekrar deneyin.',
              statusCode: status,
              code: 'SERVER_ERROR',
            );
          default:
            return ApiException(
              message: 'Beklenmeyen bir sunucu hatası oluştu ($status).',
              statusCode: status,
              code: 'BAD_RESPONSE',
            );
        }
      case DioExceptionType.cancel:
        return ApiException(
          message: 'İstek iptal edildi.',
          code: 'CANCELLED',
        );
      case DioExceptionType.connectionError:
        return ApiException(
          message: 'İnternet bağlantısı kurulamadı. Lütfen bağlantınızı kontrol edin.',
          code: 'NO_INTERNET',
        );
      default:
        return ApiException(
          message: 'Bir ağ hatası meydana geldi. Lütfen tekrar deneyin.',
          code: 'UNKNOWN',
        );
    }
  }

  @override
  String toString() => message;
}
