import 'dart:convert';

enum OrderSide { buy, sell }

class OrderModel {
  final String id;
  final String symbol;
  final OrderSide side;
  final int quantity;
  final double executionPrice;
  final double totalAmount;
  final DateTime timestamp;

  OrderModel({
    required this.id,
    required this.symbol,
    required this.side,
    required this.quantity,
    required this.executionPrice,
    required this.totalAmount,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'symbol': symbol,
      'side': side.name,
      'quantity': quantity,
      'executionPrice': executionPrice,
      'totalAmount': totalAmount,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory OrderModel.fromMap(Map<String, dynamic> map) {
    return OrderModel(
      id: map['id'] as String,
      symbol: map['symbol'] as String,
      side: OrderSide.values.firstWhere((e) => e.name == map['side']),
      quantity: map['quantity'] as int,
      executionPrice: (map['executionPrice'] as num).toDouble(),
      totalAmount: (map['totalAmount'] as num).toDouble(),
      timestamp: DateTime.parse(map['timestamp'] as String),
    );
  }

  String toJson() => json.encode(toMap());

  factory OrderModel.fromJson(String source) =>
      OrderModel.fromMap(json.decode(source) as Map<String, dynamic>);
}