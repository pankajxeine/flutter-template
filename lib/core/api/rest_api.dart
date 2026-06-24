// lib/utils/rest_api.dart
import 'dart:async';
import 'package:dio/dio.dart';

class RestApi {
  static final RestApi _instance = RestApi._internal();
  late Dio _dio;

  factory RestApi() => _instance;

  RestApi._internal() {
    _dio = Dio();
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: true,
      responseBody: true,
      error: true,
    ));
  }

  /// Initialize with tenant-specific configuration
  void init({
    required String baseUrl,
    String? tenantId,
    String? token,
    Map<String, dynamic>? extraHeaders,
  }) {
    _dio.options.baseUrl = baseUrl;
    _dio.options.headers = {
      if (tenantId != null) 'x-tenant-id': tenantId,
      if (token != null) 'Authorization': 'Bearer $token',
      ...?extraHeaders,
    };
  }

  /// Generic request method
  Future<Response> request({
    required String endpoint,
    String method = 'GET',
    Map<String, dynamic>? queryParams,
    dynamic body,
    Map<String, dynamic>? headers,
  }) async {
    try {
      final response = await _dio.request(
        endpoint,
        data: body,
        queryParameters: queryParams,
        options: Options(
          method: method,
          headers: headers,
        ),
      );
      return response;
    } on DioError catch (e) {
      // Security: sanitize error logs
      print("API Error: ${e.response?.statusCode} ${e.message}");
      rethrow;
    }
  }
}
