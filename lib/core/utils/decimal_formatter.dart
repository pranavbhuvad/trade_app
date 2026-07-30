import 'package:decimal/decimal.dart';

class DecimalFormatter {
  /// Multiplies Quantity (int) and Price (double) precisely without floating-point drift
  static Decimal calculateOrderValue(int quantity, double ltp) {
    final qtyDec = Decimal.fromInt(quantity);
    final priceDec = Decimal.parse(ltp.toStringAsFixed(2));
    return qtyDec * priceDec;
  }

  /// Calculates total P&L: (Current Price - Avg Cost) * Quantity
  static Decimal calculatePnL(int quantity, double avgCost, double currentLtp) {
    final qtyDec = Decimal.fromInt(quantity);
    final avgCostDec = Decimal.parse(avgCost.toStringAsFixed(2));
    final currentLtpDec = Decimal.parse(currentLtp.toStringAsFixed(2));
    
    return (currentLtpDec - avgCostDec) * qtyDec;
  }

  /// Calculates P&L Percentage: ((Current Value - Invested Value) / Invested Value) * 100
  static double calculatePnLPercentage(double totalInvested, double totalCurrentValue) {
    if (totalInvested == 0) return 0.0;
    return ((totalCurrentValue - totalInvested) / totalInvested) * 100;
  }

  /// Formats currency output: e.g., ₹1,520.50
  static String formatCurrency(dynamic amount) {
    double value = 0.0;
    if (amount is Decimal) {
      value = amount.toDouble();
    } else if (amount is double) {
      value = amount;
    } else if (amount is int) {
      value = amount.toDouble();
    }

    final isNegative = value < 0;
    final absVal = value.abs().toStringAsFixed(2);
    final prefix = isNegative ? '-₹' : '₹';
    return '$prefix$absVal';
  }

  /// Formats percentage output: e.g., +1.25% or -0.45%
  static String formatPercentage(double value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }
}