import 'package:flutter/foundation.dart';

class ApiEndpoints {
  static String get baseUrl =>
      kIsWeb ? 'http://localhost:3000' : 'http://10.0.2.2:3000';

  static const String exchangeBaseUrl = 'https://open.er-api.com/v6';

  static String get login => '$baseUrl/auth/login';
  static String get register => '$baseUrl/auth/register';
  static String get transactions => '$baseUrl/transactions';

  static const String latestRates = '$exchangeBaseUrl/latest/USD';
}
