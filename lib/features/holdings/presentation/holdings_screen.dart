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

    // Watch live market stream tick updates for continuous P&L recalculations
    final marketTicks = ref.watch(marketFeedStreamProvider).value ?? {};

    // 1. Calculate Aggregate Portfolio Metrics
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

    // 2. Sort Holdings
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
          return pnlB.compareTo(pnlA); // Default: P&L Descending
        case HoldingsSortType.symbol:
          return a.symbol.compareTo(b.symbol);
        case HoldingsSortType.currentValue:
          return valB.compareTo(valA);
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: Text(
          'Holdings & Portfolio',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: holdings.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.pie_chart_outline,
                      color: AppColors.textDisabled, size: 56.sp),
                  SizedBox(height: 12.h),
                  Text(
                    'No holdings in your portfolio',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 15.sp,
                    ),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Top Aggregate Portfolio Summary Card
                _AggregateSummaryCard(
                  totalInvested: totalInvested,
                  totalCurrentValue: totalCurrentValue,
                  totalPnL: totalPnL,
                  totalPnLPct: totalPnLPct,
                ),

                // Sorting Bar
                Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
                  color: AppColors.cardBackground,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'HOLDINGS (${holdings.length})',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Row(
                        children: [
                          Text(
                            'Sort by: ',
                            style: TextStyle(
                              color: AppColors.textDisabled,
                              fontSize: 11.sp,
                            ),
                          ),
                          DropdownButton<HoldingsSortType>(
                            value: sortType,
                            dropdownColor: AppColors.cardBackground,
                            underline: const SizedBox(),
                            isDense: true,
                            style: TextStyle(
                              color: AppColors.primaryBlue,
                              fontSize: 12.sp,
                              fontWeight: FontWeight.bold,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: HoldingsSortType.pnl,
                                child: Text('P&L'),
                              ),
                              DropdownMenuItem(
                                value: HoldingsSortType.symbol,
                                child: Text('Symbol'),
                              ),
                              DropdownMenuItem(
                                value: HoldingsSortType.currentValue,
                                child: Text('Value'),
                              ),
                            ],
                            onChanged: (val) {
                              if (val != null) {
                                ref.read(holdingsSortProvider.notifier).state =
                                    val;
                              }
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1, color: AppColors.border),

                // Holdings Position List
                Expanded(
                  child: ListView.builder(
                    itemCount: sortedHoldings.length,
                    itemBuilder: (context, index) {
                      final item = sortedHoldings[index];
                      return _HoldingRowTile(
                        key: ValueKey(item.symbol),
                        holding: item,
                        onTap: () => onOpenTradeTicket(item.symbol),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}

class _AggregateSummaryCard extends StatelessWidget {
  final double totalInvested;
  final double totalCurrentValue;
  final double totalPnL;
  final double totalPnLPct;

  const _AggregateSummaryCard({
    required this.totalInvested,
    required this.totalCurrentValue,
    required this.totalPnL,
    required this.totalPnLPct,
  });

  @override
  Widget build(BuildContext context) {
    final isProfit = totalPnL >= 0;
    final pnlColor = isProfit ? AppColors.priceUp : AppColors.priceDown;

    return Container(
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
                  Text(
                    'Invested Value',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 11.sp),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    DecimalFormatter.formatCurrency(totalInvested),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    'Current Value',
                    style: TextStyle(
                        color: AppColors.textSecondary, fontSize: 11.sp),
                  ),
                  SizedBox(height: 2.h),
                  Text(
                    DecimalFormatter.formatCurrency(totalCurrentValue),
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ],
          ),
          SizedBox(height: 12.h),
          const Divider(color: AppColors.border),
          SizedBox(height: 8.h),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Total P&L',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 13.sp,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Row(
                children: [
                  Text(
                    '${DecimalFormatter.formatCurrency(totalPnL)} ',
                    style: TextStyle(
                      color: pnlColor,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '(${DecimalFormatter.formatPercentage(totalPnLPct)})',
                    style: TextStyle(
                      color: pnlColor,
                      fontSize: 12.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HoldingRowTile extends ConsumerWidget {
  final HoldingModel holding;
  final VoidCallback onTap;

  const _HoldingRowTile({
    super.key,
    required this.holding,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tick = ref.watch(singleStockTickProvider(holding.symbol));
    final ltp = tick?.ltp ?? holding.avgCost;

    final investedVal = holding.quantity * holding.avgCost;
    final currentVal = holding.quantity * ltp;
    final pnl = currentVal - investedVal;
    final pnlPct = DecimalFormatter.calculatePnLPercentage(investedVal, currentVal);

    final isProfit = pnl >= 0;
    final pnlColor = isProfit ? AppColors.priceUp : AppColors.priceDown;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.border, width: 0.8.r),
            ),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    holding.symbol,
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 15.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'P&L: ${DecimalFormatter.formatCurrency(pnl)}',
                    style: TextStyle(
                      color: pnlColor,
                      fontSize: 14.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 6.h),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Qty: ${holding.quantity} • Avg: ${DecimalFormatter.formatCurrency(holding.avgCost)}',
                    style: TextStyle(
                      color: AppColors.textSecondary,
                      fontSize: 12.sp,
                    ),
                  ),
                  Text(
                    'LTP: ${DecimalFormatter.formatCurrency(ltp)} (${DecimalFormatter.formatPercentage(pnlPct)})',
                    style: TextStyle(
                      color: pnlColor,
                      fontSize: 12.sp,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}