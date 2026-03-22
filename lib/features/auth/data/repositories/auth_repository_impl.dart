import '../../../../core/storage/secure_storage_service.dart';
import '../../domain/entities/user_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../datasources/auth_remote_data_source.dart';

class AuthRepositoryImpl implements AuthRepository {
  final AuthRemoteDataSource remoteDataSource;
  final SecureStorageService secureStorage;

  AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.secureStorage,
  });

  @override
  Future<UserEntity> login(String email, String password) async {
    final result = await remoteDataSource.login(email, password);
    await secureStorage.saveAccessToken(result.accessToken);
    await secureStorage.saveRefreshToken(result.refreshToken);
    return result.user;
  }

  @override
  Future<UserEntity> register(String name, String email, String password) async {
    final result = await remoteDataSource.register(name, email, password);
    await secureStorage.saveAccessToken(result.accessToken);
    await secureStorage.saveRefreshToken(result.refreshToken);
    return result.user;
  }

  @override
  Future<void> logout() async {
    await secureStorage.clearTokens();
  }

  @override
  Future<bool> isAuthenticated() async {
    final token = await secureStorage.getAccessToken();
    return token != null && token.isNotEmpty;
  }
}