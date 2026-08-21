import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:reorderables/reorderables.dart';
import '../../../../core/constants/app_stocks.dart';
import '../../../../core/theme/app_colors.dart';
import '../../providers/watchlist_provider.dart';
import '../widgets/stock_row_item.dart';

class WatchlistScreen extends ConsumerWidget {
  final Function(String symbol) onOpenTradeTicket;

  const WatchlistScreen({
    super.key,
    required this.onOpenTradeTicket,
  });

  void _showAddStockPicker(BuildContext context, WidgetRef ref, List<String> currentSymbols) {
    final available = AppStocks.symbols
        .where((s) => !currentSymbols.contains(s))
        .toList();

    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.cardBackground,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16.r)),
      ),
      builder: (ctx) => Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: EdgeInsets.all(16.r),
            child: Text(
              'Add Stock',
              style: TextStyle(
                color: AppColors.textPrimary,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(color: AppColors.border),
          if (available.isEmpty)
            Padding(
              padding: EdgeInsets.all(24.r),
              child: Text(
                'All 10 stocks are already in this watchlist.',
                style: TextStyle(color: AppColors.textSecondary, fontSize: 13.sp),
              ),
            )
          else
            Expanded(
              child: ListView.builder(
                itemCount: available.length,
                itemBuilder: (context, index) {
                  final symbol = available[index];
                  return ListTile(
                    title: Text(
                      symbol,
                      style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp),
                    ),
                    trailing: Icon(
                      Icons.add_circle_outline,
                      color: AppColors.primaryBlue,
                      size: 20.sp,
                    ),
                    onTap: () {
                      ref.read(watchlistProvider.notifier).addStockToActive(symbol);
                      Navigator.pop(ctx);
                    },
                  );
                },
              ),
            ),
        ],
      ),
    );
  }

  void _showCreateDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.cardBackground,
        title: Text('Create Watchlist', style: TextStyle(color: AppColors.textPrimary, fontSize: 16.sp)),
        content: TextField(
          controller: controller,
          style: TextStyle(color: AppColors.textPrimary, fontSize: 14.sp),
          decoration: const InputDecoration(
            hintText: 'e.g., Banking Stocks',
            hintStyle: TextStyle(color: AppColors.textDisabled),
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                ref.read(watchlistProvider.notifier).createWatchlist(controller.text);
                Navigator.pop(ctx);
              }
            },
            child: const Text('Create'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final watchlistState = ref.watch(watchlistProvider);
    final activeWatchlist = watchlistState.activeWatchlist;
    final symbols = activeWatchlist?.symbols ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.cardBackground,
        elevation: 0,
        title: Text(
          'Watchlists',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontSize: 18.sp,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, color: AppColors.primaryBlue, size: 24.sp),
            onPressed: () => _showAddStockPicker(context, ref, symbols),
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            height: 48.h,
            color: AppColors.cardBackground,
            child: Row(
              children: [
                Expanded(
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: watchlistState.watchlists.length,
                    itemBuilder: (context, index) {
                      final item = watchlistState.watchlists[index];
                      final isSelected = item.id == watchlistState.activeWatchlistId;

                      return GestureDetector(
                        onTap: () => ref.read(watchlistProvider.notifier).selectWatchlist(item.id),
                        child: Container(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border(
                              bottom: BorderSide(
                                color: isSelected ? AppColors.primaryBlue : Colors.transparent,
                                width: 2.h,
                              ),
                            ),
                          ),
                          child: Text(
                            item.name,
                            style: TextStyle(
                              color: isSelected ? AppColors.primaryBlue : AppColors.textSecondary,
                              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                              fontSize: 13.sp,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                IconButton(
                  icon: Icon(Icons.create_new_folder_outlined, color: AppColors.textSecondary, size: 20.sp),
                  onPressed: () => _showCreateDialog(context, ref),
                ),
              ],
            ),
          ),
          Expanded(
            child: symbols.isEmpty
                ? Center(
                    child: Text(
                      'This watchlist is empty.',
                      style: TextStyle(color: AppColors.textSecondary, fontSize: 14.sp),
                    ),
                  )
                : CustomScrollView(
                    slivers: [
                      ReorderableSliverList(
                        delegate: ReorderableSliverChildBuilderDelegate(
                          (context, index) {
                            final symbol = symbols[index];
                            return StockRowItem(
                              key: ValueKey(symbol),
                              symbol: symbol,
                              onTap: () => onOpenTradeTicket(symbol),
                              onRemove: () => ref.read(watchlistProvider.notifier).removeStockFromActive(symbol),
                            );
                          },
                          childCount: symbols.length,
                        ),
                        onReorder: (oldIndex, newIndex) {
                          ref.read(watchlistProvider.notifier).reorderActiveStocks(oldIndex, newIndex);
                        },
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}