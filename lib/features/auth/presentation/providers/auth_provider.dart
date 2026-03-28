import 'package:flutter/material.dart';

import '../../data/repositories/auth_repository_impl.dart';

class AuthProvider extends ChangeNotifier {
  AuthProvider(this._repository);

  final AuthRepositoryImpl _repository;

  bool isLoading = false;
  bool isAuthenticated = false;
  String? errorMessage;

  Future<void> checkAuthStatus() async {
    isLoading = true;
    notifyListeners();

    isAuthenticated = await _repository.isAuthenticated();

    isLoading = false;
    notifyListeners();
  }

  Future<bool> login({
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _repository.login(email: email, password: password);
      isAuthenticated = true;
      return true;
    } catch (e) {
      errorMessage = 'Не вдалося увійти. Перевір email та пароль.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      await _repository.register(
        name: name,
        email: email,
        password: password,
      );
      isAuthenticated = true;
      return true;
    } catch (e) {
      errorMessage = 'Не вдалося зареєструватися.';
      return false;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<void> logout() async {
    await _repository.logout();
    isAuthenticated = false;
    notifyListeners();
  }
}
