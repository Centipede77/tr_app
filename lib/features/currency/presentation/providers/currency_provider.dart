import 'package:flutter/material.dart';

import '../../data/repositories/currency_repository_impl.dart';

class CurrencyProvider extends ChangeNotifier {
  CurrencyProvider(this._repository);

  final CurrencyRepositoryImpl _repository;

  Map<String, dynamic>? ratesResponse;
  bool isLoading = false;
  String? errorMessage;

  Future<void> loadRates() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      ratesResponse = await _repository.getRates();
    } catch (e) {
      errorMessage = 'Не вдалося завантажити курси валют';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  double convert({
    required double amount,
    required String targetCurrency,
  }) {
    final rates = Map<String, dynamic>.from(ratesResponse?['rates'] as Map? ?? {});
    final rate = (rates[targetCurrency] as num?)?.toDouble() ?? 0;
    return amount * rate;
  }
}
