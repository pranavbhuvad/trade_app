import 'dart:async';
import 'dart:math';
import '../../../core/constants/app_stocks.dart';
import '../models/stock_tick.dart';

class MockMarketFeed {
  final Map<String, double> _currentPrices = {};
  final Map<String, double> _basePrices = {};
  final Map<String, StockTick> _latestMap = {};

  final _controller = StreamController<Map<String, StockTick>>.broadcast();
  Timer? _timer;
  int _tickRateMs = 200;

  MockMarketFeed() {
    _initPrices();
    _startFeed();
  }

  Stream<Map<String, StockTick>> get feedStream => _controller.stream;
  Map<String, StockTick> get latestState => Map.unmodifiable(_latestMap);
  int get tickRateMs => _tickRateMs;

  void setTickRate(int milliseconds) {
    if (milliseconds > 0) {
      _tickRateMs = milliseconds;
      _startFeed();
    }
  }

  void _initPrices() {
    final now = DateTime.now();
    for (final symbol in AppStocks.symbols) {
      final startPrice = AppStocks.initialPrices[symbol] ?? 1000.0;
      _currentPrices[symbol] = startPrice;
      _basePrices[symbol] = startPrice;
      _latestMap[symbol] = StockTick(
        symbol: symbol,
        ltp: startPrice,
        change: 0.0,
        changePercentage: 0.0,
        isUp: true,
        timestamp: now,
      );
    }
  }

  void _startFeed() {
    _timer?.cancel();
    _timer = Timer.periodic(Duration(milliseconds: _tickRateMs), (_) {
      _generateRandomTick();
    });
  }

  void _generateRandomTick() {
    final random = Random();
    final symbol = AppStocks.symbols[random.nextInt(AppStocks.symbols.length)];
    final oldPrice = _currentPrices[symbol]!;

    final percentageDelta = (random.nextDouble() - 0.49) * 0.004;
    final rawNewPrice = oldPrice * (1 + percentageDelta);
    final newPrice = double.parse(rawNewPrice.toStringAsFixed(2));

    _currentPrices[symbol] = newPrice;

    final basePrice = _basePrices[symbol]!;
    final change = double.parse((newPrice - basePrice).toStringAsFixed(2));
    final changePercentage = double.parse(((change / basePrice) * 100).toStringAsFixed(2));
    final isUp = newPrice >= oldPrice;

    final updatedTick = StockTick(
      symbol: symbol,
      ltp: newPrice,
      change: change,
      changePercentage: changePercentage,
      isUp: isUp,
      timestamp: DateTime.now(),
    );

    _latestMap[symbol] = updatedTick;

    if (!_controller.isClosed) {
      _controller.add(Map.unmodifiable(_latestMap));
    }
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}