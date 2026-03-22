import '../../../../core/storage/cache_service.dart';
import '../../../../core/utils/connectivity_service.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/repositories/transaction_repository.dart';
import '../datasources/transaction_remote_data_source.dart';
import '../models/transaction_model.dart';

class TransactionRepositoryImpl implements TransactionRepository {
  final TransactionRemoteDataSource remoteDataSource;
  final CacheService cacheService;
  final ConnectivityService connectivityService;

  TransactionRepositoryImpl({
    required this.remoteDataSource,
    required this.cacheService,
    required this.connectivityService,
  });

  static const String cacheKey = 'transactions_cache';

  @override
  Future<List<TransactionEntity>> getTransactions() async {
    final connected = await connectivityService.isConnected();

    if (connected) {
      final transactions = await remoteDataSource.getTransactions();
      await cacheService.saveData(
        cacheKey,
        transactions.map((e) => e.toJson()).toList(),
      );
      return transactions;
    } else {
      final cached = cacheService.getData<List>(cacheKey) ?? [];
      return cached
          .map((e) => TransactionModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
  }

  @override
  Future<TransactionEntity> addTransaction(TransactionEntity transaction) async {
    final model = TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      category: transaction.category,
      description: transaction.description,
      date: transaction.date,
      type: transaction.type,
    );
    return remoteDataSource.addTransaction(model);
  }

  @override
  Future<void> deleteTransaction(String id) async {
    await remoteDataSource.deleteTransaction(id);
  }

  @override
  Future<TransactionEntity> updateTransaction(TransactionEntity transaction) async {
    final model = TransactionModel(
      id: transaction.id,
      amount: transaction.amount,
      category: transaction.category,
      description: transaction.description,
      date: transaction.date,
      type: transaction.type,
    );
    return remoteDataSource.updateTransaction(model);
  }
}