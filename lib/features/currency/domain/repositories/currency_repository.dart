import '../../data/models/currency_rate_model.dart';

abstract class CurrencyRepository {
  Future<CurrencyRateModel> getLatestRates();
}