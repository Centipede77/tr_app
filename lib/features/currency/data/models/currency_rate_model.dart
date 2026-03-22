class CurrencyRateModel {
  final String base;
  final Map<String, dynamic> rates;
  final int timestamp;

  CurrencyRateModel({
    required this.base,
    required this.rates,
    required this.timestamp,
  });

  factory CurrencyRateModel.fromJson(Map<String, dynamic> json) {
    return CurrencyRateModel(
      base: json['base_code'] ?? 'USD',
      rates: Map<String, dynamic>.from(json['rates'] ?? {}),
      timestamp: DateTime.now().millisecondsSinceEpoch,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'base': base,
      'rates': rates,
      'timestamp': timestamp,
    };
  }

  factory CurrencyRateModel.fromCache(Map<String, dynamic> json) {
    return CurrencyRateModel(
      base: json['base'],
      rates: Map<String, dynamic>.from(json['rates']),
      timestamp: json['timestamp'],
    );
  }
}