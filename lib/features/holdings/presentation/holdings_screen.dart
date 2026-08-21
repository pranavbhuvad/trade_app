import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/decimal_formatter.dart';
import '../../market_feed/providers/market_feed_provider.dart';
import '../models/holding_model.dart';
import '../providers/holdings_provider.dart';

class HoldingsScreen extends ConsumerWidget {
  final Function(String symbol) onOpenTradeTicket;

  const HoldingsScreen({
    super.key,
    required this.onOpenTradeTicket,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final holdings = ref.watch(holdingsProvider);
    final sortType = ref.watch(holdingsSortProvider);
    final marketTicks = ref.watch(marketFeedStreamProvider).value ?? {};

    double totalInvested = 0.0;
    double totalCurrentValue = 0.0;

    for (final holding in holdings) {
      final ltp = marketTicks[holding.symbol]?.ltp ?? holding.avgCost;
      totalInvested += holding.quantity * holding.avgCost;
      totalCurrentValue += holding.quantity * ltp;
    }

    final totalPnL = totalCurrentValue - totalInvested;
    final totalPnLPct =
        DecimalFormatter.calculatePnLPercentage(totalInvested, totalCurrentValue);

    List<HoldingModel> sortedHoldings = List.from(holdings);
    sortedHoldings.sort((a, b) {
      final ltpA = marketTicks[a.symbol]?.ltp ?? a.avgCost;
      final ltpB = marketTicks[b.symbol]?.ltp ?? b.avgCost;

      final valA = a.quantity * ltpA;
      final valB = b.quantity * ltpB;

      final pnlA = valA - (a.quantity * a.avgCost);
      final pnlB = valB - (b.quantity * b.avgCost);

      switch (sortType) {
        case HoldingsSortType.pnl:
          return pnlB.compareTo(pnlA);
        case HoldingsSortType.symbol:
          return a.symbol.compareTo(b.symbol);
        case HoldingsSortType.currentValue:
          return valB.compareTo(valA);
      }
    });

    final isProfit = totalPnL >= 0;
    final pnlColor = isProfit ? AppColors.priceUp : AppColors.priceDown;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: Text(
          'Holdings & Portfolio',
          style: TextStyle(color: AppColors.textPrimary, fontSize: 18.sp, fontWeight: FontWeight.bold),
        ),
      ),
      body: holdings.isEmpty
          ? Center(
              child: Text(
                'No holdings in your portfolio',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 15.sp),
              ),
            )
          : Column(
              children: [
                Container(
                  margin: EdgeInsets.all(12.r),
                  padding: EdgeInsets.all(16.r),
                  decoration: BoxDecoration(
                    color: AppColors.cardBackground,
                    borderRadius: BorderRadius.circular(12.r),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Invested Value', style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp)),
                              SizedBox(height: 2.h),
                              Text(DecimalFormatter.formatCurrency(totalInvested),
                                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp, fontWeight: FontWeight.bold)),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Text('Current Value', style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp)),
                              SizedBox(height: 2.h),
                              Text(DecimalFormatter.formatCurrency(totalCurrentValue),
                                  style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp, fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                      SizedBox(height: 10.h),
                      const Divider(color: AppColors.border),
                      SizedBox(height: 6.h),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('Total P&L', style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp, fontWeight: FontWeight.w600)),
                          Text(
                            '${DecimalFormatter.formatCurrency(totalPnL)} (${DecimalFormatter.formatPercentage(totalPnLPct)})',
                            style: TextStyle(color: pnlColor, fontSize: 14.sp, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  color: AppColors.cardBackground,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('HOLDINGS (${holdings.length})',
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 11.sp, fontWeight: FontWeight.bold)),
                      DropdownButton<HoldingsSortType>(
                        value: sortType,
                        dropdownColor: AppColors.cardBackground,
                        underline: const SizedBox(),
                        isDense: true,
                        style: TextStyle(color: AppColors.primaryBlue, fontSize: 12.sp, fontWeight: FontWeight.bold),
                        items: const [
                          DropdownMenuItem(value: HoldingsSortType.pnl, child: Text('P&L')),
                          DropdownMenuItem(value: HoldingsSortType.symbol, child: Text('Symbol')),
                          DropdownMenuItem(value: HoldingsSortType.currentValue, child: Text('Value')),
                        ],
                        onChanged: (val) {
                          if (val != null) ref.read(holdingsSortProvider.notifier).state = val;
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),
                Expanded(
                  child: ListView.builder(
                    itemCount: sortedHoldings.length,
                    itemBuilder: (context, index) {
                      final item = sortedHoldings[index];
                      final tick = ref.watch(singleStockTickProvider(item.symbol));
                      final ltp = tick?.ltp ?? item.avgCost;
                      final invested = item.quantity * item.avgCost;
                      final current = item.quantity * ltp;
                      final pnl = current - invested;
                      final pnlPct = DecimalFormatter.calculatePnLPercentage(invested, current);
                      final rowColor = pnl >= 0 ? AppColors.priceUp : AppColors.priceDown;

                      return Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () => onOpenTradeTicket(item.symbol),
                          child: Container(
                            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
                            decoration: BoxDecoration(
                              border: Border(bottom: BorderSide(color: AppColors.border, width: 0.8.r)),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(item.symbol, style: TextStyle(color: AppColors.textPrimary, fontSize: 15.sp, fontWeight: FontWeight.bold)),
                                    Text('P&L: ${DecimalFormatter.formatCurrency(pnl)}',
                                        style: TextStyle(color: rowColor, fontSize: 14.sp, fontWeight: FontWeight.bold)),
                                  ],
                                ),
                                SizedBox(height: 4.h),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text('Qty: ${item.quantity} • Avg: ${DecimalFormatter.formatCurrency(item.avgCost)}',
                                        style: TextStyle(color: AppColors.textSecondary, fontSize: 12.sp)),
                                    Text('LTP: ${DecimalFormatter.formatCurrency(ltp)} (${DecimalFormatter.formatPercentage(pnlPct)})',
                                        style: TextStyle(color: rowColor, fontSize: 12.sp)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}