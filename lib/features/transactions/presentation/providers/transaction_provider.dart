import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';

class TransactionProvider extends ChangeNotifier {
  final TransactionRepository repository;

  TransactionProvider(this.repository);

  List<TransactionEntity> _transactions = [];
  bool _isLoading = false;
  String _filter = 'all';
  String? _errorMessage;

  List<TransactionEntity> get transactions {
    if (_filter == 'income') {
      return _transactions.where((e) => e.type == 'income').toList();
    }
    if (_filter == 'expense') {
      return _transactions.where((e) => e.type == 'expense').toList();
    }
    return _transactions;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  String get filter => _filter;

  Future<void> loadTransactions() async {
    try {
      _isLoading = true;
      notifyListeners();

      _transactions = await repository.getTransactions();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setFilter(String value) {
    _filter = value;
    notifyListeners();
  }

  Future<void> addTransaction({
    required double amount,
    required String category,
    required String description,
    required DateTime date,
    required String type,
  }) async {
    final transaction = TransactionEntity(
      id: const Uuid().v4(),
      amount: amount,
      category: category,
      description: description,
      date: date,
      type: type,
    );

    await repository.addTransaction(transaction);
    await loadTransactions();
  }

  Future<void> updateTransaction(TransactionEntity transaction) async {
    await repository.updateTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await repository.deleteTransaction(id);
    await loadTransactions();
  }
}