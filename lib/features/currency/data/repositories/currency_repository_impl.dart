import '../../../../core/storage/cache_service.dart';
import '../../domain/repositories/currency_repository.dart';
import '../datasources/currency_remote_data_source.dart';
import '../models/currency_rate_model.dart';

class CurrencyRepositoryImpl implements CurrencyRepository {
  final CurrencyRemoteDataSource remoteDataSource;
  final CacheService cacheService;

  CurrencyRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  static const String ratesKey = 'currency_rates';

  @override
  Future<CurrencyRateModel> getLatestRates() async {
    final cached = cacheService.getData<Map>(ratesKey);

    if (cached != null) {
      final model = CurrencyRateModel.fromCache(Map<String, dynamic>.from(cached));
      final diff = DateTime.now().millisecondsSinceEpoch - model.timestamp;

      if (diff < const Duration(hours: 1).inMilliseconds) {
        return model;
      }
    }

    final fresh = await remoteDataSource.getLatestRates();
    await cacheService.saveData(ratesKey, fresh.toJson());
    return fresh;
  }
}