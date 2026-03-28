import 'package:flutter/material.dart';

import '../../../transactions/data/models/transaction_model.dart';

class AnalyticsProvider extends ChangeNotifier {
  List<TransactionModel> _transactions = [];

  void setTransactions(List<TransactionModel> value) {
    _transactions = value;
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((t) => t.isIncome)
      .fold(0, (sum, t) => sum + t.amount);

  double get totalExpense => _transactions
      .where((t) => t.isExpense)
      .fold(0, (sum, t) => sum + t.amount);

  double get balance => totalIncome - totalExpense;

  Map<String, double> get expensesByCategory {
    final result = <String, double>{};
    for (final item in _transactions.where((t) => t.isExpense)) {
      result[item.category] = (result[item.category] ?? 0) + item.amount;
    }
    return result;
  }
}
