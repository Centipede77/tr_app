import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/currency_rate_model.dart';

class CurrencyRemoteDataSource {
  final Dio dio;

  CurrencyRemoteDataSource(this.dio);

  Future<CurrencyRateModel> getLatestRates() async {
    final response = await dio.get(
      ApiEndpoints.latestRates,
      options: Options(baseUrl: ''),
    );
    return CurrencyRateModel.fromJson(response.data);
  }
}