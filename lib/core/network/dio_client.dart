import 'package:dio/dio.dart';

import '../storage/secure_storage_service.dart';

class DioClient {
  DioClient({required this.secureStorage}) {
    dio = Dio();

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await secureStorage.readToken();
          if (token != null && token.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          handler.next(options);
        },
      ),
    );
  }

  final SecureStorageService secureStorage;
  late final Dio dio;
}
