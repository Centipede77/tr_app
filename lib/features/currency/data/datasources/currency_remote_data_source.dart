import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';

class CurrencyRemoteDataSource {
  CurrencyRemoteDataSource(this._dio);

  final Dio _dio;

  Future<Map<String, dynamic>> getRates() async {
    final response = await _dio.get(ApiEndpoints.latestRates);
    return Map<String, dynamic>.from(response.data);
  }
}
