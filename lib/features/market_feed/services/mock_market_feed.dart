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
  
  // Default tick interval in milliseconds (200ms = 5 ticks/sec)
  int _tickRateMs = 200;

  MockMarketFeed() {
    _initPrices();
    _startFeed();
  }

  /// Exposes the real-time broadcast stream of stock tick updates
  Stream<Map<String, StockTick>> get feedStream => _controller.stream;

  /// Returns the current state of all stock ticks
  Map<String, StockTick> get latestState => Map.unmodifiable(_latestMap);

  /// Allows dynamically changing tick rate for debug stress testing
  int get tickRateMs => _tickRateMs;

  void setTickRate(int milliseconds) {
    if (milliseconds > 0) {
      _tickRateMs = milliseconds;
      _startFeed(); // Restart timer with new interval
    }
  }

  void _initPrices() {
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
    // Pick a random stock from the 10 available symbols
    final symbol = AppStocks.symbols[random.nextInt(AppStocks.symbols.length)];
    
    final oldPrice = _currentPrices[symbol]!;
    
    // Simulate price movement (-0.2% to +0.2% variation per tick)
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
    );

    _latestMap[symbol] = updatedTick;

    // Broadcast the full updated map so state observers receive immutable snapshots
    if (!_controller.isClosed) {
      _controller.add(Map.unmodifiable(_latestMap));
    }
  }

  void dispose() {
    _timer?.cancel();
    _controller.close();
  }
}