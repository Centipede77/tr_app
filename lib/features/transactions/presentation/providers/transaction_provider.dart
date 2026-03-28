import 'package:flutter/material.dart';

import '../../data/models/transaction_model.dart';
import '../../data/repositories/transaction_repository_impl.dart';

class TransactionProvider extends ChangeNotifier {
  TransactionProvider(this._repository);

  final TransactionRepositoryImpl _repository;

  List<TransactionModel> transactions = [];
  String selectedFilter = 'all';
  bool isLoading = false;
  String? errorMessage;

  List<TransactionModel> get filteredTransactions {
    if (selectedFilter == 'income') {
      return transactions.where((t) => t.isIncome).toList();
    }
    if (selectedFilter == 'expense') {
      return transactions.where((t) => t.isExpense).toList();
    }
    return transactions;
  }

  Future<void> loadTransactions() async {
    try {
      isLoading = true;
      errorMessage = null;
      notifyListeners();

      transactions = await _repository.getTransactions();
    } catch (e) {
      errorMessage = 'Не вдалося завантажити транзакції';
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String filter) {
    selectedFilter = filter;
    notifyListeners();
  }

  Future<bool> addTransaction(TransactionModel transaction) async {
    try {
      await _repository.addTransaction(transaction);
      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = 'Не вдалося додати транзакцію';
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateTransaction(TransactionModel transaction) async {
    try {
      await _repository.updateTransaction(transaction);
      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = 'Не вдалося оновити транзакцію';
      notifyListeners();
      return false;
    }
  }

  Future<bool> deleteTransaction(String id) async {
    try {
      await _repository.deleteTransaction(id);
      await loadTransactions();
      return true;
    } catch (e) {
      errorMessage = 'Не вдалося видалити транзакцію';
      notifyListeners();
      return false;
    }
  }
}
