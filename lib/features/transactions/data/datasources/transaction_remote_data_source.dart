import 'package:dio/dio.dart';

import '../../../../core/network/api_endpoints.dart';
import '../models/transaction_model.dart';

class TransactionRemoteDataSource {
  TransactionRemoteDataSource(this._dio);

  final Dio _dio;

  Future<List<TransactionModel>> getTransactions() async {
    final response = await _dio.get(
      ApiEndpoints.transactions,
      queryParameters: {'_sort': 'date', '_order': 'desc'},
    );

    final list = List<Map<String, dynamic>>.from(response.data as List);
    return list.map(TransactionModel.fromJson).toList();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await _dio.post(
      ApiEndpoints.transactions,
      data: transaction.toJson(),
    );
  }

  Future<void> updateTransaction(TransactionModel transaction) async {
    await _dio.put(
      '${ApiEndpoints.transactions}/${transaction.id}',
      data: transaction.toJson(),
    );
  }

  Future<void> deleteTransaction(String id) async {
    await _dio.delete('${ApiEndpoints.transactions}/$id');
  }
}
