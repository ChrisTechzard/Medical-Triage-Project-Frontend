import 'package:dio/dio.dart';
import '../config/app_config.dart';

/// Real-backend HTTP client (ready for integration).
/// Currently the app runs in mock mode by default (AppConfig.useMocks).
/// When backend is available, set USE_MOCKS=false and point API_BASE_URL to it.
class ApiClient {
  ApiClient({Dio? dio}) : _dio = dio ?? Dio(_baseOptions());

  final Dio _dio;

  static BaseOptions _baseOptions() => BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 10),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json', 'Accept': 'application/json'},
      );

  void setAuthToken(String? token) {
    if (token == null || token.isEmpty) {
      _dio.options.headers.remove('Authorization');
    } else {
      _dio.options.headers['Authorization'] = 'Bearer $token';
    }
  }

  Future<Response<dynamic>> get(String path, {Map<String, dynamic>? query}) => _dio.get(path, queryParameters: query);
  Future<Response<dynamic>> post(String path, {Object? data}) => _dio.post(path, data: data);
  Future<Response<dynamic>> put(String path, {Object? data}) => _dio.put(path, data: data);
  Future<Response<dynamic>> patch(String path, {Object? data}) => _dio.patch(path, data: data);
}

class ApiException implements Exception {
  final String message;
  final int? statusCode;
  ApiException(this.message, {this.statusCode});

  @override
  String toString() => message;

  static ApiException fromDio(DioException e) {
    final status = e.response?.statusCode;
    final data = e.response?.data;
    if (data is Map && data['detail'] is String) {
      return ApiException(data['detail'] as String, statusCode: status);
    }
    if (status == 401) return ApiException('Session expired. Please sign in again.', statusCode: status);
    if (status == 403) return ApiException('You do not have permission to perform this action.', statusCode: status);
    if (status == 404) return ApiException('Requested resource was not found.', statusCode: status);
    if (status != null && status >= 500) return ApiException('Server error. Please try again.', statusCode: status);
    return ApiException('Network error. Check your connection and try again.', statusCode: status);
  }
}
