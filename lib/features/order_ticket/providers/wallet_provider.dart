import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../watchlist/providers/watchlist_provider.dart';
import '../models/order_model.dart';

class WalletNotifier extends StateNotifier<double> {
  final SharedPreferences _prefs;
  static const String _walletKey = 'key_plain_wallet_v1';
  static const double _initialBalance = 100000.0;

  WalletNotifier(this._prefs) : super(_initialBalance) {
    _loadBalance();
  }

  void _loadBalance() {
    state = _prefs.getDouble(_walletKey) ?? _initialBalance;
  }

  Future<void> updateBalance(double newBalance) async {
    state = newBalance;
    await _prefs.setDouble(_walletKey, newBalance);
  }
}

final walletProvider = StateNotifierProvider<WalletNotifier, double>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return WalletNotifier(prefs);
});

class OrderHistoryNotifier extends StateNotifier<List<OrderModel>> {
  final SharedPreferences _prefs;
  static const String _ordersKey = 'key_plain_orders_v1';

  OrderHistoryNotifier(this._prefs) : super([]) {
    _loadOrders();
  }

  void _loadOrders() {
    final rawJson = _prefs.getString(_ordersKey);
    if (rawJson != null) {
      final List<dynamic> decoded = jsonDecode(rawJson);
      state = decoded.map((item) => OrderModel.fromMap(item)).toList();
    }
  }

  Future<void> addOrder(OrderModel order) async {
    state = [order, ...state];
    final rawList = state.map((o) => o.toMap()).toList();
    await _prefs.setString(_ordersKey, jsonEncode(rawList));
  }
}

final orderHistoryProvider =
    StateNotifierProvider<OrderHistoryNotifier, List<OrderModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return OrderHistoryNotifier(prefs);
});