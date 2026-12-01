import 'package:flutter/foundation.dart';

class ApiConfig {
  ApiConfig._();

  static String overrideBaseUrl = '';
  static String apiKey = '';

  static const String _productionBaseUrl =
  String.fromEnvironment('API_BASE_URL');

  static String get baseUrl {
    if (overrideBaseUrl.isNotEmpty) {
      return overrideBaseUrl;
    }

    if (_productionBaseUrl.isNotEmpty) {
      return _productionBaseUrl;
    }

    if (kIsWeb) {
      return 'http://localhost:8000';
    } else if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    } else {
      return 'http://localhost:8000';
    }
  }

  static const Duration timeout = Duration(seconds: 60);
}