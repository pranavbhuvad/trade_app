import 'dart:convert';

class HoldingModel {
  final String symbol;
  final int quantity;
  final double avgCost;

  const HoldingModel({
    required this.symbol,
    required this.quantity,
    required this.avgCost,
  });

  HoldingModel copyWith({
    String? symbol,
    int? quantity,
    double? avgCost,
  }) {
    return HoldingModel(
      symbol: symbol ?? this.symbol,
      quantity: quantity ?? this.quantity,
      avgCost: avgCost ?? this.avgCost,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'symbol': symbol,
      'quantity': quantity,
      'avgCost': avgCost,
    };
  }

  factory HoldingModel.fromMap(Map<String, dynamic> map) {
    return HoldingModel(
      symbol: map['symbol'] as String,
      quantity: map['quantity'] as int,
      avgCost: (map['avgCost'] as num).toDouble(),
    );
  }

  String toJson() => json.encode(toMap());

  factory HoldingModel.fromJson(String source) =>
      HoldingModel.fromMap(json.decode(source) as Map<String, dynamic>);
}