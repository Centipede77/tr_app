import 'package:hive/hive.dart';

class CacheService {
  final Box _box = Hive.box('cacheBox');

  Future<void> saveJson(String key, Map<String, dynamic> value) async {
    await _box.put(key, value);
  }

  Map<String, dynamic>? readJson(String key) {
    final value = _box.get(key);
    if (value is Map) {
      return Map<String, dynamic>.from(value);
    }
    return null;
  }

  Future<void> remove(String key) async {
    await _box.delete(key);
  }
}
