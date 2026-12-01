import 'package:dio/dio.dart';
import '../../core/constants/api_config.dart';

class ApiException implements Exception {
  final int statusCode;
  final String code;
  final String message;
  final dynamic details;

  ApiException({
    required this.statusCode,
    required this.code,
    required this.message,
    this.details,
  });

  @override
  String toString() => 'ApiException [$code] ($statusCode): $message';
}

class ApiService {
  late final Dio _dio;

  ApiService({Dio? dio}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: ApiConfig.timeout,
            receiveTimeout: ApiConfig.timeout,
            sendTimeout: ApiConfig.timeout,
            headers: {
              'Content-Type': 'application/json',
              'Accept': 'application/json',
              if (ApiConfig.apiKey.isNotEmpty) 'X-API-Key': ApiConfig.apiKey,
            },
          ),
        );
  }

  void updateBaseUrl(String newUrl) {
    ApiConfig.overrideBaseUrl = newUrl;
    _dio.options.baseUrl = ApiConfig.baseUrl;
  }

  void updateApiKey(String key) {
    ApiConfig.apiKey = key;
    if (key.isNotEmpty) {
      _dio.options.headers['X-API-Key'] = key;
    } else {
      _dio.options.headers.remove('X-API-Key');
    }
  }

  Future<Map<String, dynamic>> checkHealth() async {
    try {
      final response = await _dio.get('/api/health');
      return _unwrapEnvelope(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> analyzeTransparency({
    required String product,
    String? brand,
    List<String>? claims,
    String? officialUrl,
    bool includeNews = false,
    String country = 'in',
    bool forceRefresh = false,
  }) async {
    try {
      final response = await _dio.post(
        '/api/transparency/analyze',
        data: {
          'product': product,
          if (brand != null && brand.isNotEmpty) 'brand': brand,
          if (claims != null && claims.isNotEmpty) 'claims': claims,
          if (officialUrl != null && officialUrl.isNotEmpty) 'official_url': officialUrl,
          'include_news': includeNews,
          'country': country,
          'force_refresh': forceRefresh,
        },
      );
      return _unwrapEnvelope(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> compareProducts({
    required String productA,
    String? productB,
    bool discoverSimilar = true,
    String country = 'in',
    bool forceRefresh = false,
  }) async {
    try {
      final response = await _dio.post(
        '/api/products/compare',
        data: {
          'product_a': productA,
          if (productB != null && productB.isNotEmpty) 'product_b': productB,
          'discover_similar': discoverSimilar,
          'country': country,
          'force_refresh': forceRefresh,
        },
      );
      return _unwrapEnvelope(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> analyzeDemand({
    required String topic,
    String? location,
    bool includeTrends = true,
    bool includeNews = false,
    String country = 'in',
    bool forceRefresh = false,
  }) async {
    try {
      final response = await _dio.post(
        '/api/demand/analyze',
        data: {
          'topic': topic,
          if (location != null && location.isNotEmpty) 'location': location,
          'include_trends': includeTrends,
          'include_news': includeNews,
          'country': country,
          'force_refresh': forceRefresh,
        },
      );
      return _unwrapEnvelope(response);
    } catch (e) {
      throw _handleError(e);
    }
  }

  Map<String, dynamic> _unwrapEnvelope(Response response) {
    final body = response.data;
    if (body is Map<String, dynamic>) {
      final success = body['success'] == true;
      if (success) {
        return body;
      } else {
        final err = body['error'] as Map<String, dynamic>?;
        throw ApiException(
          statusCode: response.statusCode ?? 400,
          code: err?['code']?.toString() ?? 'api_error',
          message: err?['message']?.toString() ?? 'FastAPI returned an error',
          details: err?['details'],
        );
      }
    }
    throw ApiException(
      statusCode: response.statusCode ?? 500,
      code: 'invalid_response',
      message: 'Invalid response format received from FastAPI server',
    );
  }

  ApiException _handleError(dynamic error) {
    if (error is ApiException) return error;
    if (error is DioException) {
      final status = error.response?.statusCode ?? 500;
      final body = error.response?.data;
      if (body is Map<String, dynamic> && body['error'] is Map<String, dynamic>) {
        final err = body['error'] as Map<String, dynamic>;
        return ApiException(
          statusCode: status,
          code: err['code']?.toString() ?? 'api_error',
          message: err['message']?.toString() ?? 'Backend server error',
          details: err['details'],
        );
      }
      if (error.type == DioExceptionType.connectionTimeout ||
          error.type == DioExceptionType.receiveTimeout) {
        return ApiException(
          statusCode: 408,
          code: 'timeout',
          message: 'Connection timed out while waiting for FastAPI intelligence backend. Please verify server is running at ${ApiConfig.baseUrl}',
        );
      }
      if (error.type == DioExceptionType.connectionError) {
        return ApiException(
          statusCode: 503,
          code: 'connection_error',
          message: 'Could not connect to FastAPI server at ${ApiConfig.baseUrl}. Please check network connection or verify local server status.',
        );
      }
      return ApiException(
        statusCode: status,
        code: 'network_error',
        message: error.message ?? 'Network error occurred while calling Tathya API',
      );
    }
    return ApiException(
      statusCode: 500,
      code: 'unknown_error',
      message: error.toString(),
    );
  }
}
