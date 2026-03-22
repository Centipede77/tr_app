import 'package:dio/dio.dart';
import '../../../../core/network/api_endpoints.dart';
import '../models/transaction_model.dart';

class TransactionRemoteDataSource {
  final Dio dio;

  TransactionRemoteDataSource(this.dio);

  Future<List<TransactionModel>> getTransactions() async {
    final response = await dio.get(ApiEndpoints.transactions);
    return (response.data as List)
        .map((e) => TransactionModel.fromJson(e))
        .toList();
  }

  Future<TransactionModel> addTransaction(TransactionModel model) async {
    final response = await dio.post(
      ApiEndpoints.transactions,
      data: model.toJson(),
    );
    return TransactionModel.fromJson(response.data);
  }

  Future<TransactionModel> updateTransaction(TransactionModel model) async {
    final response = await dio.put(
      '${ApiEndpoints.transactions}/${model.id}',
      data: model.toJson(),
    );
    return TransactionModel.fromJson(response.data);
  }

  Future<void> deleteTransaction(String id) async {
    await dio.delete('${ApiEndpoints.transactions}/$id');
  }
}