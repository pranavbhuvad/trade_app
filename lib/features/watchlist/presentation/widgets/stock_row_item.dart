import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/utils/decimal_formatter.dart';
import '../../../market_feed/providers/market_feed_provider.dart';

class StockRowItem extends ConsumerStatefulWidget {
  final String symbol;
  final VoidCallback onTap;
  final VoidCallback onRemove;

  const StockRowItem({
    super.key,
    required this.symbol,
    required this.onTap,
    required this.onRemove,
  });

  @override
  ConsumerState<StockRowItem> createState() => _StockRowItemState();
}

class _StockRowItemState extends ConsumerState<StockRowItem>
    with SingleTickerProviderStateMixin {
  late AnimationController _flashController;
  late Animation<Color?> _colorAnimation;
  double? _previousLtp;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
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
    final tick = ref.watch(singleStockTickProvider(widget.symbol));

    if (tick != null) {
      if (_previousLtp != null && _previousLtp != tick.ltp) {
        _triggerFlash(tick.ltp >= _previousLtp!);
      }
      _previousLtp = tick.ltp;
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
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 12.h),
            decoration: BoxDecoration(
              border: Border(
                bottom: BorderSide(color: AppColors.border, width: 0.8.r),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.drag_indicator,
                  color: AppColors.textDisabled,
                  size: 20.sp,
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.symbol,
                        style: TextStyle(
                          color: AppColors.textPrimary,
                          fontSize: 15.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 2.h),
                      Text(
                        'NSE',
                        style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: 11.sp,
                        ),
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      DecimalFormatter.formatCurrency(ltp),
                      style: TextStyle(
                        color: color,
                        fontSize: 15.sp,
                        fontWeight: FontWeight.w600,
                      ),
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
                SizedBox(width: 8.w),
                IconButton(
                  icon: Icon(
                    Icons.close,
                    color: AppColors.textSecondary,
                    size: 18.sp,
                  ),
                  onPressed: widget.onRemove,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}