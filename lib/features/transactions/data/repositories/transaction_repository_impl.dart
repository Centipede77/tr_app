import '../datasources/transaction_remote_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl {
  TransactionRepositoryImpl({
    required this.remoteDataSource,
  });

  final TransactionRemoteDataSource remoteDataSource;

  Future<List<TransactionModel>> getTransactions() {
    return remoteDataSource.getTransactions();
  }

  Future<void> addTransaction(TransactionModel transaction) {
    return remoteDataSource.addTransaction(transaction);
  }

  Future<void> updateTransaction(TransactionModel transaction) {
    return remoteDataSource.updateTransaction(transaction);
  }

  Future<void> deleteTransaction(String id) {
    return remoteDataSource.deleteTransaction(id);
  }
}
