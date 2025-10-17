import 'package:dio/dio.dart';
import '../constants/app_constants.dart';
import '../errors/exceptions.dart';

class ApiClient {
  late final Dio _dio;

  ApiClient() {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConstants.baseUrl,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          'Content-Type': 'application/json',
        },
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          // Add access key to all requests
          options.queryParameters['access_key'] = AppConstants.accessKey;
          handler.next(options);
        },
        onError: (error, handler) {
          if (error.response != null) {
            final statusCode = error.response!.statusCode;
            final message = error.response!.data?['message'] ?? 'Server error occurred';
            
            switch (statusCode) {
              case 400:
                throw ServerException('Bad Request: $message');
              case 401:
                throw ServerException('Unauthorized: $message');
              case 403:
                throw ServerException('Forbidden: $message');
              case 404:
                throw ServerException('Not Found: $message');
              case 500:
                throw ServerException('Internal Server Error: $message');
              default:
                throw ServerException('Server error: $message');
            }
          } else if (error.type == DioExceptionType.connectionTimeout ||
                     error.type == DioExceptionType.receiveTimeout) {
            throw NetworkException('Connection timeout. Please check your internet connection.');
          } else if (error.type == DioExceptionType.connectionError) {
            throw NetworkException('No internet connection. Please check your network.');
          } else {
            throw NetworkException('Network error: ${error.message}');
          }
        },
      ),
    );
  }

  Future<Map<String, dynamic>> get(
    String path, {
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.get(
        path,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException('Connection timeout. Please check your internet connection.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw NetworkException('No internet connection. Please check your network.');
      } else {
        rethrow;
      }
    }
  }

  Future<Map<String, dynamic>> post(
    String path, {
    Map<String, dynamic>? data,
    Map<String, dynamic>? queryParameters,
  }) async {
    try {
      final response = await _dio.post(
        path,
        data: data,
        queryParameters: queryParameters,
      );
      return response.data;
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkException('Connection timeout. Please check your internet connection.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw NetworkException('No internet connection. Please check your network.');
      } else {
        rethrow;
      }
    }
  }
}
