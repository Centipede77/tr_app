import 'package:dio/dio.dart';
import '../../storage/secure_storage_service.dart';
import '../api_endpoints.dart';

class AuthInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorageService secureStorage;

  bool _isRefreshing = false;

  AuthInterceptor({
    required this.dio,
    required this.secureStorage,
  });

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await secureStorage.getAccessToken();

    final isAuthRoute = options.path.contains('/auth/login') ||
        options.path.contains('/auth/register') ||
        options.path.contains('/auth/refresh');

    if (token != null && !isAuthRoute) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode == 401 &&
        !err.requestOptions.path.contains('/auth/refresh') &&
        !_isRefreshing) {
      _isRefreshing = true;

      try {
        final refreshToken = await secureStorage.getRefreshToken();

        if (refreshToken == null) {
          await secureStorage.clearTokens();
          return handler.next(err);
        }

        final response = await dio.post(
          ApiEndpoints.refresh,
          data: {'refreshToken': refreshToken},
          options: Options(headers: {'Authorization': null}),
        );

        final newAccessToken = response.data['accessToken'];
        final newRefreshToken = response.data['refreshToken'];

        await secureStorage.saveAccessToken(newAccessToken);
        await secureStorage.saveRefreshToken(newRefreshToken);

        final clonedRequest = await dio.fetch(
          err.requestOptions
            ..headers['Authorization'] = 'Bearer $newAccessToken',
        );

        _isRefreshing = false;
        return handler.resolve(clonedRequest);
      } catch (_) {
        _isRefreshing = false;
        await secureStorage.clearTokens();
      }
    }

    handler.next(err);
  }
}