class StockTick {
  final String symbol;
  final double ltp;
  final double change;
  final double changePercentage;
  final bool isUp;
  final DateTime timestamp;

  StockTick({
    required this.symbol,
    required this.ltp,
    required this.change,
    required this.changePercentage,
    required this.isUp,
    DateTime? timestamp,
  }) : timestamp = timestamp ?? DateTime.now();

  StockTick copyWith({
    String? symbol,
    double? ltp,
    double? change,
    double? changePercentage,
    bool? isUp,
    DateTime? timestamp,
  }) {
    return StockTick(
      symbol: symbol ?? this.symbol,
      ltp: ltp ?? this.ltp,
      change: change ?? this.change,
      changePercentage: changePercentage ?? this.changePercentage,
      isUp: isUp ?? this.isUp,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'symbol': symbol,
      'ltp': ltp,
      'change': change,
      'changePercentage': changePercentage,
      'isUp': isUp,
      'timestamp': timestamp.toIso8601String(),
    };
  }

  factory StockTick.fromJson(Map<String, dynamic> json) {
    return StockTick(
      symbol: json['symbol'] as String,
      ltp: (json['ltp'] as num).toDouble(),
      change: (json['change'] as num).toDouble(),
      changePercentage: (json['changePercentage'] as num).toDouble(),
      isUp: json['isUp'] as bool,
      timestamp: DateTime.parse(json['timestamp'] as String),
    );
  }
}