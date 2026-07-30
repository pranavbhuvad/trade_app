import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/constants/app_stocks.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/decimal_formatter.dart';
import '../../models/stock_tick.dart';
import '../../providers/market_feed_provider.dart';

class LivePricesScreen extends ConsumerWidget {
  final Function(String symbol) onOpenTradeTicket;

  const LivePricesScreen({
    super.key,
    required this.onOpenTradeTicket,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTickRate = ref.watch(tickRateProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: Text(
          'Live Market Mimic',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: Column(
        children: [
          // Debug Controller for Stress Testing
          _TickRateDebugCard(currentTickRate: currentTickRate),

          // Header Bar
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
            color: AppColors.cardBackground,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'SYMBOL / EXCHANGE',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                Text(
                  'LTP / CHANGE (%)',
                  style: TextStyle(
                    color: AppColors.textSecondary,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: AppColors.border),

          // Real-time Stock List Grid
          Expanded(
            child: ListView.builder(
              itemCount: AppStocks.symbols.length,
              itemBuilder: (context, index) {
                final symbol = AppStocks.symbols[index];
                return _LivePriceTile(
                  key: ValueKey(symbol),
                  symbol: symbol,
                  onTap: () => onOpenTradeTicket(symbol),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Debug Control Header to adjust tick speed and stress-test the UI
class _TickRateDebugCard extends ConsumerWidget {
  final int currentTickRate;

  const _TickRateDebugCard({required this.currentTickRate});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      margin: EdgeInsets.all(12.r),
      padding: EdgeInsets.all(12.r),
      decoration: BoxDecoration(
        color: AppColors.cardBackground,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(Icons.speed, color: AppColors.primaryBlue, size: 18.sp),
                  SizedBox(width: 8.w),
                  Text(
                    'Feed Tick Rate',
                    style: TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 13.sp,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 4.h),
                decoration: BoxDecoration(
                  color: currentTickRate <= 20
                      ? AppColors.priceDownFlash
                      : AppColors.border,
                  borderRadius: BorderRadius.circular(6.r),
                ),
                child: Text(
                  currentTickRate <= 20
                      ? 'STRESS MODE (${(1000 / currentTickRate).round()} ticks/s)'
                      : '$currentTickRate ms/tick',
                  style: TextStyle(
                    color: currentTickRate <= 20
                        ? AppColors.priceDown
                        : AppColors.textSecondary,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),
          Row(
            children: [
              _SpeedChip(
                label: 'Normal (1s)',
                isSelected: currentTickRate == 1000,
                onTap: () => ref
                    .read(tickRateProvider.notifier)
                    .updateTickRate(1000),
              ),
              SizedBox(width: 6.w),
              _SpeedChip(
                label: 'Fast (200ms)',
                isSelected: currentTickRate == 200,
                onTap: () =>
                    ref.read(tickRateProvider.notifier).updateTickRate(200),
              ),
              SizedBox(width: 6.w),
              _SpeedChip(
                label: 'Stress (20ms)',
                isSelected: currentTickRate == 20,
                onTap: () =>
                    ref.read(tickRateProvider.notifier).updateTickRate(20),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SpeedChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _SpeedChip({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(vertical: 6.h),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primaryBlue : AppColors.background,
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(
              color: isSelected ? AppColors.primaryBlue : AppColors.border,
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.white : AppColors.textSecondary,
              fontSize: 11.sp,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }
}

/// Individual stock row listening specifically to its own symbol tick
class _LivePriceTile extends ConsumerStatefulWidget {
  final String symbol;
  final VoidCallback onTap;

  const _LivePriceTile({
    super.key,
    required this.symbol,
    required this.onTap,
  });

  @override
  ConsumerState<_LivePriceTile> createState() => _LivePriceTileState();
}

class _LivePriceTileState extends ConsumerState<_LivePriceTile>
    with SingleTickerProviderStateMixin {
  late AnimationController _flashController;
  late Animation<Color?> _colorAnimation;
  double? _lastLtp;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );
    _colorAnimation = ColorTween(
      begin: Colors.transparent,
      end: Colors.transparent,
    ).animate(_flashController);
  }

  void _triggerFlash(bool isUp) {
    final flashColor = isUp ? AppColors.priceUpFlash : AppColors.priceDownFlash;
    setState(() {
      _colorAnimation = ColorTween(
        begin: flashColor,
        end: Colors.transparent,
      ).animate(CurvedAnimation(
        parent: _flashController,
        curve: Curves.easeOut,
      ));
    });
    _flashController.forward(from: 0.0);
  }

  @override
  void dispose() {
    _flashController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Isolated provider subscription per tile prevents rebuilding un-ticked rows
    final tick = ref.watch(singleStockTickProvider(widget.symbol));

    if (tick != null) {
      if (_lastLtp != null && _lastLtp != tick.ltp) {
        _triggerFlash(tick.ltp >= _lastLtp!);
      }
      _lastLtp = tick.ltp;
    }

    final ltp = tick?.ltp ?? 0.0;
    final change = tick?.change ?? 0.0;
    final changePct = tick?.changePercentage ?? 0.0;
    final isPositive = change >= 0;
    final color = isPositive ? AppColors.priceUp : AppColors.priceDown;

    return AnimatedBuilder(
      animation: _colorAnimation,
      builder: (context, child) {
        return Container(
          color: _colorAnimation.value,
          child: child,
        );
      },
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onTap,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 14.h),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border, width: 0.8.r),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.symbol,
                      style: TextStyle(
                        color: AppColors.textPrimary,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 2.h),
                    Row(
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(
                              horizontal: 4.w, vertical: 1.h),
                          decoration: BoxDecoration(
                            color: AppColors.border,
                            borderRadius: BorderRadius.circular(3.r),
                          ),
                          child: Text(
                            'EQ',
                            style: TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: 9.sp,
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Text(
                          'NSE',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 11.sp,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Row(
                      children: [
                        Icon(
                          isPositive
                              ? Icons.arrow_drop_up
                              : Icons.arrow_drop_down,
                          color: color,
                          size: 20.sp,
                        ),
                        Text(
                          DecimalFormatter.formatCurrency(ltp),
                          style: TextStyle(
                            color: color,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),
                    Text(
                      '${DecimalFormatter.formatCurrency(change)} (${DecimalFormatter.formatPercentage(changePct)})',
                      style: TextStyle(
                        color: color,
                        fontSize: 11.sp,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}