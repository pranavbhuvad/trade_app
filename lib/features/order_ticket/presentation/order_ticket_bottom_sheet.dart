import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:trade_app/features/holdings/models/holding_model.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/decimal_formatter.dart';
import '../../holdings/providers/holdings_provider.dart';
import '../../market_feed/providers/market_feed_provider.dart';
import '../models/order_model.dart';
import '../providers/wallet_provider.dart';

class OrderTicketBottomSheet extends ConsumerStatefulWidget {
  final String symbol;

  const OrderTicketBottomSheet({
    super.key,
    required this.symbol,
  });

  static void show(BuildContext context, String symbol) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => OrderTicketBottomSheet(symbol: symbol),
    );
  }

  @override
  ConsumerState<OrderTicketBottomSheet> createState() =>
      _OrderTicketBottomSheetState();
}

class _OrderTicketBottomSheetState
    extends ConsumerState<OrderTicketBottomSheet> {
  OrderSide _side = OrderSide.buy;
  final TextEditingController _qtyController = TextEditingController(text: '1');
  String? _validationError;

  @override
  void dispose() {
    _qtyController.dispose();
    super.dispose();
  }

  int get _parsedQuantity {
    final val = int.tryParse(_qtyController.text.trim());
    return (val != null && val > 0) ? val : 0;
  }

  bool _validateOrder(double currentLtp, double walletBalance, int heldQty) {
    final qty = _parsedQuantity;

    if (qty <= 0) {
      setState(() => _validationError = 'Enter a valid quantity (minimum 1)');
      return false;
    }

    final totalValueDecimal = DecimalFormatter.calculateOrderValue(qty, currentLtp);
    final totalValue = totalValueDecimal.toDouble();

    if (_side == OrderSide.buy) {
      if (totalValue > walletBalance) {
        setState(() {
          _validationError =
              'Insufficient funds. Required: ${DecimalFormatter.formatCurrency(totalValue)}';
        });
        return false;
      }
    } else {
      if (qty > heldQty) {
        setState(() {
          _validationError =
              'Insufficient holdings. Available: $heldQty shares';
        });
        return false;
      }
    }

    setState(() => _validationError = null);
    return true;
  }

  void _executeOrder(double currentLtp, double walletBalance, int heldQty) {
    if (!_validateOrder(currentLtp, walletBalance, heldQty)) return;

    final qty = _parsedQuantity;
    final totalValueDecimal = DecimalFormatter.calculateOrderValue(qty, currentLtp);
    final totalValue = totalValueDecimal.toDouble();

    final order = OrderModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      symbol: widget.symbol,
      side: _side,
      quantity: qty,
      executionPrice: currentLtp,
      totalAmount: totalValue,
    );

    // 1. Record Order
    ref.read(orderHistoryProvider.notifier).addOrder(order);

    // 2. Update Wallet Balance
    final newBalance = _side == OrderSide.buy
        ? walletBalance - totalValue
        : walletBalance + totalValue;
    ref.read(walletProvider.notifier).updateBalance(newBalance);

    // 3. Update Portfolio Holdings
    ref.read(holdingsProvider.notifier).recordTrade(
          symbol: widget.symbol,
          quantity: qty,
          price: currentLtp,
          isBuy: _side == OrderSide.buy,
        );

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        backgroundColor:
            _side == OrderSide.buy ? AppColors.buyGreen : AppColors.sellRed,
        content: Text(
          'SUCCESS: ${_side.name.toUpperCase()} $qty ${widget.symbol} @ ${DecimalFormatter.formatCurrency(currentLtp)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tick = ref.watch(singleStockTickProvider(widget.symbol));
    final walletBalance = ref.watch(walletProvider);
    final holdings = ref.watch(holdingsProvider);

    final currentLtp = tick?.ltp ?? 0.0;
    final qty = _parsedQuantity;
    final orderValueDecimal = DecimalFormatter.calculateOrderValue(qty, currentLtp);

    final holding = holdings.firstWhere(
      (h) => h.symbol == widget.symbol,
      orElse: () => HoldingModel(symbol: widget.symbol, quantity: 0, avgCost: 0),
    );

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: EdgeInsets.all(20.r),
        decoration: BoxDecoration(
          color: AppColors.cardBackground,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20.r)),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: Symbol & Live LTP
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.symbol,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Holding Qty: ${holding.quantity}',
                      style: TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: 12.sp,
                      ),
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      DecimalFormatter.formatCurrency(currentLtp),
                      style: TextStyle(
                        color: (tick?.change ?? 0) >= 0
                            ? AppColors.priceUp
                            : AppColors.priceDown,
                        fontSize: 18.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      'Live Price Tick',
                      style: TextStyle(
                        color: AppColors.textDisabled,
                        fontSize: 10.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 16.h),

            // Segmented Buy/Sell Selector
            Container(
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _side = OrderSide.buy;
                          _validationError = null;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _side == OrderSide.buy
                              ? AppColors.buyGreen
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          'BUY',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: GestureDetector(
                      onTap: () {
                        setState(() {
                          _side = OrderSide.sell;
                          _validationError = null;
                        });
                      },
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 10.h),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _side == OrderSide.sell
                              ? AppColors.sellRed
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Text(
                          'SELL',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14.sp,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 16.h),

            // Quantity Input Box
            Text(
              'Quantity',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12.sp,
              ),
            ),
            SizedBox(height: 6.h),
            TextField(
              controller: _qtyController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
              onChanged: (_) {
                _validateOrder(currentLtp, walletBalance, holding.quantity);
              },
              decoration: InputDecoration(
                filled: true,
                fillColor: AppColors.background,
                contentPadding:
                    EdgeInsets.symmetric(horizontal: 12.w, vertical: 12.h),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: const BorderSide(color: AppColors.border),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8.r),
                  borderSide: const BorderSide(color: AppColors.primaryBlue),
                ),
              ),
            ),
            SizedBox(height: 12.h),

            // Inline Validation Error Display
            if (_validationError != null) ...[
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 8.h),
                decoration: BoxDecoration(
                  color: AppColors.priceDownFlash,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error_outline,
                        color: AppColors.priceDown, size: 16.sp),
                    SizedBox(width: 8.w),
                    Expanded(
                      child: Text(
                        _validationError!,
                        style: TextStyle(
                          color: AppColors.priceDown,
                          fontSize: 12.sp,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: 12.h),
            ],

            // Financial Summary Breakdown
            Container(
              padding: EdgeInsets.all(12.r),
              decoration: BoxDecoration(
                color: AppColors.background,
                borderRadius: BorderRadius.circular(8.r),
              ),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Available Margin:',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12.sp),
                      ),
                      Text(
                        DecimalFormatter.formatCurrency(walletBalance),
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 12.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 6.h),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Projected Order Value:',
                        style: TextStyle(
                            color: AppColors.textSecondary, fontSize: 12.sp),
                      ),
                      Text(
                        DecimalFormatter.formatCurrency(orderValueDecimal),
                        style: TextStyle(
                          color: AppColors.primaryBlue,
                          fontSize: 13.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 20.h),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 48.h,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _side == OrderSide.buy
                      ? AppColors.buyGreen
                      : AppColors.sellRed,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                ),
                onPressed: () {
                  _executeOrder(currentLtp, walletBalance, holding.quantity);
                },
                child: Text(
                  '${_side.name.toUpperCase()} ${widget.symbol}',
                  style: TextStyle(
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}