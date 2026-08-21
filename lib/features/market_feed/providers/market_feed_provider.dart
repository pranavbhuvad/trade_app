import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/stock_tick.dart';
import '../services/mock_market_feed.dart';

final mockMarketFeedProvider = Provider<MockMarketFeed>((ref) {
  final feed = MockMarketFeed();
  ref.onDispose(() => feed.dispose());
  return feed;
});

final marketFeedStreamProvider = StreamProvider<Map<String, StockTick>>((ref) {
  final feed = ref.watch(mockMarketFeedProvider);
  return feed.feedStream;
});

class TickRateNotifier extends StateNotifier<int> {
  final MockMarketFeed _feed;

  TickRateNotifier(this._feed) : super(_feed.tickRateMs);

  void updateTickRate(int milliseconds) {
    _feed.setTickRate(milliseconds);
    state = milliseconds;
  }
}

final tickRateProvider = StateNotifierProvider<TickRateNotifier, int>((ref) {
  final feed = ref.watch(mockMarketFeedProvider);
  return TickRateNotifier(feed);
});

final singleStockTickProvider = Provider.family<StockTick?, String>((ref, symbol) {
  final feedAsync = ref.watch(marketFeedStreamProvider);
  return feedAsync.when(
    data: (ticks) => ticks[symbol],
    loading: () => ref.read(mockMarketFeedProvider).latestState[symbol],
    error: (_, __) => null,
  );
});