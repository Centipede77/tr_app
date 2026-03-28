import '../../../../core/storage/secure_storage_service.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl {
  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  Future<void> login({
    required String email,
    required String password,
  }) async {
    final data = await remoteDataSource.login(
      email: email,
      password: password,
    );
    await secureStorage.saveToken(data['accessToken'] as String);
  }

  Future<void> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await remoteDataSource.register(
      name: name,
      email: email,
      password: password,
    );
    await secureStorage.saveToken(data['accessToken'] as String);
  }

  Future<bool> isAuthenticated() async {
    final token = await secureStorage.readToken();
    return token != null && token.isNotEmpty;
  }

  Future<void> logout() async {
    await secureStorage.deleteToken();
  }
}
