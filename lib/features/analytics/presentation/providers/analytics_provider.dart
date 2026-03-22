import 'package:flutter/material.dart';
import '../../../transactions/domain/entities/transaction_entity.dart';

class AnalyticsProvider extends ChangeNotifier {
  List<TransactionEntity> _transactions = [];

  void setTransactions(List<TransactionEntity> transactions) {
    _transactions = transactions;
    notifyListeners();
  }

  double get totalIncome => _transactions
      .where((e) => e.type == 'income')
      .fold(0, (sum, item) => sum + item.amount);

  double get totalExpense => _transactions
      .where((e) => e.type == 'expense')
      .fold(0, (sum, item) => sum + item.amount);

  double get balance => totalIncome - totalExpense;

  Map<String, double> get expensesByCategory {
    final Map<String, double> result = {};
    for (final tx in _transactions.where((e) => e.type == 'expense')) {
      result[tx.category] = (result[tx.category] ?? 0) + tx.amount;
    }
    return result;
  }
}