import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../watchlist/providers/watchlist_provider.dart';
import '../models/order_model.dart';

// ==========================================
// 1. WALLET PROVIDER (Cash / Margin Balance)
// ==========================================

class WalletNotifier extends StateNotifier<double> {
  final SharedPreferences _prefs;
  static const String _walletKey = 'key_user_wallet_balance_v1';
  static const double _initialBalance = 100000.0; // Initial Virtual Balance: ₹1,00,000.00

  WalletNotifier(this._prefs) : super(_initialBalance) {
    _loadBalance();
  }

  /// Loads stored balance from local storage or defaults to ₹1,00,000.00
  void _loadBalance() {
    state = _prefs.getDouble(_walletKey) ?? _initialBalance;
  }

  /// Updates current cash balance and persists the state
  Future<void> updateBalance(double newBalance) async {
    state = newBalance;
    await _prefs.setDouble(_walletKey, newBalance);
  }

  /// Resets balance back to default capital (Useful for testing)
  Future<void> resetBalance() async {
    state = _initialBalance;
    await _prefs.setDouble(_walletKey, _initialBalance);
  }
}

/// Provider exposing the cash wallet balance (double)
final walletProvider = StateNotifierProvider<WalletNotifier, double>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return WalletNotifier(prefs);
});

// ==========================================
// 2. ORDER HISTORY PROVIDER (Trade Records)
// ==========================================

class OrderHistoryNotifier extends StateNotifier<List<OrderModel>> {
  final SharedPreferences _prefs;
  static const String _ordersKey = 'key_user_orders_history_v1';

  OrderHistoryNotifier(this._prefs) : super([]) {
    _loadOrders();
  }

  /// Restores trade history across app restarts
  void _loadOrders() {
    final rawJson = _prefs.getString(_ordersKey);
    if (rawJson != null) {
      try {
        final List<dynamic> decoded = jsonDecode(rawJson);
        state = decoded.map((item) => OrderModel.fromMap(item)).toList();
      } catch (_) {
        state = [];
      }
    }
  }

  /// Records a new buy/sell order and saves to local storage
  Future<void> addOrder(OrderModel order) async {
    state = [order, ...state]; // Inserts latest order at top
    final rawList = state.map((o) => o.toMap()).toList();
    await _prefs.setString(_ordersKey, jsonEncode(rawList));
  }

  /// Clears all past order records
  Future<void> clearHistory() async {
    state = [];
    await _prefs.remove(_ordersKey);
  }
}

/// Provider exposing the list of executed trade orders
final orderHistoryProvider =
    StateNotifierProvider<OrderHistoryNotifier, List<OrderModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return OrderHistoryNotifier(prefs);
});