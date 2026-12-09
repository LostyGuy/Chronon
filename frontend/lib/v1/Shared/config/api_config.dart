import 'package:flutter/foundation.dart';

abstract final class ApiConfig {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: kDebugMode
        ? 'http://127.0.0.1:8000'
        : 'https://chronon-backend.vercel.app',
  );
}
