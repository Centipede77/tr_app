import 'package:flutter/material.dart';
import '../../domain/repositories/currency_repository.dart';

class CurrencyProvider extends ChangeNotifier {
  final CurrencyRepository repository;

  CurrencyProvider(this.repository);

  bool _isLoading = false;
  String? _errorMessage;
  Map<String, dynamic> _rates = {};
  String _baseCurrency = 'USD';

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic> get rates => _rates;
  String get baseCurrency => _baseCurrency;

  Future<void> loadRates() async {
    try {
      _isLoading = true;
      notifyListeners();

      final result = await repository.getLatestRates();
      _baseCurrency = result.base;
      _rates = result.rates;
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  double convert(double amount, String targetCurrency) {
    final rate = (_rates[targetCurrency] as num?)?.toDouble() ?? 1.0;
    return amount * rate;
  }
}