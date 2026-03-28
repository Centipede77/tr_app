class TransactionModel {
  TransactionModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.description,
    required this.date,
    required this.type,
  });

  final String id;
  final String userId;
  final double amount;
  final String category;
  final String description;
  final DateTime date;
  final String type;

  bool get isIncome => type == 'income';
  bool get isExpense => type == 'expense';

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id'].toString(),
      userId: json['userId'].toString(),
      amount: (json['amount'] as num).toDouble(),
      category: json['category'] as String,
      description: (json['description'] ?? '') as String,
      date: DateTime.parse(json['date'] as String),
      type: json['type'] as String,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'amount': amount,
      'category': category,
      'description': description,
      'date': date.toIso8601String(),
      'type': type,
    };
  }
}
