import 'package:dio/dio.dart';

class ApiException implements Exception {
  final String message;
  ApiException(this.message);

  @override
  String toString() => message;
}

class ApiClient {
  final Dio _dio;

  ApiClient({String? token})
      : _dio = Dio(
          BaseOptions(
            baseUrl: 'https://jsonplaceholder.typicode.com',
            connectTimeout: const Duration(seconds: 8),
            receiveTimeout: const Duration(seconds: 8),
            headers: {
              'Content-Type': 'application/json',
              if (token != null) 'Authorization': 'Bearer $token',
            },
          ),
        );

  Future<dynamic> get(String path) async {
    try {
      final response = await _dio.get(path);
      final code = response.statusCode ?? 0;
      if (code >= 200 && code < 300) {
        return response.data;
      }
      throw ApiException('Помилка сервера (HTTP $code)');
    } on DioException catch (e) {
      throw ApiException(_mapDioError(e));
    } catch (e) {
      if (e is ApiException) rethrow;
      throw ApiException('Невідома мережева помилка: $e');
    }
  }

  String _mapDioError(DioException e) {
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return 'Час очікування відповіді сервера вичерпано';
    }
    final status = e.response?.statusCode;
    if (status == 401) return 'Помилка авторизації (401)';
    if (status == 404) return 'Ресурс не знайдено (404)';
    if (status != null && status >= 500) {
      return 'Внутрішня помилка сервера ($status)';
    }
    return 'Немає з’єднання із сервером';
  }
}