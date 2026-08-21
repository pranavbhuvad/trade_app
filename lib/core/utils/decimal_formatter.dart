import 'package:decimal/decimal.dart';

class DecimalFormatter {
  static Decimal calculateOrderValue(int quantity, double ltp) {
    final qtyDec = Decimal.fromInt(quantity);
    final priceDec = Decimal.parse(ltp.toStringAsFixed(2));
    return qtyDec * priceDec;
  }

  static double calculatePnLPercentage(double totalInvested, double totalCurrentValue) {
    if (totalInvested == 0.0) return 0.0;
    return ((totalCurrentValue - totalInvested) / totalInvested) * 100;
  }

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

  static String formatPercentage(double value) {
    final prefix = value >= 0 ? '+' : '';
    return '$prefix${value.toStringAsFixed(2)}%';
  }
}