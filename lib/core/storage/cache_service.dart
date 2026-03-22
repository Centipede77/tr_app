import 'package:hive/hive.dart';

class CacheService {
  final Box _box = Hive.box('cacheBox');

  Future<void> saveData(String key, dynamic value) async {
    await _box.put(key, value);
  }

  T? getData<T>(String key) {
    return _box.get(key) as T?;
  }

  Future<void> deleteData(String key) async {
    await _box.delete(key);
  }

  bool hasData(String key) => _box.containsKey(key);
}