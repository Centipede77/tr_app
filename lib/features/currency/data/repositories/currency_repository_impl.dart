import '../../../../core/storage/cache_service.dart';
import '../datasources/currency_remote_data_source.dart';

class CurrencyRepositoryImpl {
  CurrencyRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
  });

  final CurrencyRemoteDataSource remoteDataSource;
  final CacheService cacheService;

  static const _cacheKey = 'rates_cache';

  Future<Map<String, dynamic>> getRates() async {
    final cached = cacheService.readJson(_cacheKey);
    if (cached != null) {
      final savedAt = DateTime.tryParse(cached['savedAt']?.toString() ?? '');
      if (savedAt != null && DateTime.now().difference(savedAt).inMinutes < 60) {
        return Map<String, dynamic>.from(cached['data'] as Map);
      }
    }

    final fresh = await remoteDataSource.getRates();
    await cacheService.saveJson(
      _cacheKey,
      {
        'savedAt': DateTime.now().toIso8601String(),
        'data': fresh,
      },
    );
    return fresh;
  }
}
