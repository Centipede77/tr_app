class ApiEndpoints {
  static const String baseUrl = 'http://10.0.2.2:3000';
  static const String exchangeBaseUrl = 'https://open.er-api.com/v6';

  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String refresh = '/auth/refresh';

  static const String transactions = '/transactions';

  static const String latestRates = '$exchangeBaseUrl/latest/USD';
}