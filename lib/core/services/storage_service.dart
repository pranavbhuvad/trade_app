import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class StorageService {
  static const String _keyWatchlists = 'key_watchlists';
  static const String _keyWalletBalance = 'key_wallet_balance';
  static const String _keyHoldings = 'key_holdings';
  static const String _keyOrders = 'key_orders';

  final SharedPreferences _prefs;

  StorageService(this._prefs);

  // --- Watchlists Persistence ---
  Future<bool> saveWatchlists(Map<String, List<String>> watchlists) async {
    final rawJson = jsonEncode(watchlists);
    return await _prefs.setString(_keyWatchlists, rawJson);
  }

  Map<String, List<String>> loadWatchlists() {
    final rawJson = _prefs.getString(_keyWatchlists);
    if (rawJson == null) {
      // Default initial watchlist if none exists
      return {
        'My First Watchlist': ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'SBIN']
      };
    }
    final Map<String, dynamic> decoded = jsonDecode(rawJson);
    return decoded.map((key, value) => MapEntry(key, List<String>.from(value)));
  }

  // --- Wallet Persistence ---
  Future<bool> saveWalletBalance(double balance) async {
    return await _prefs.setDouble(_keyWalletBalance, balance);
  }

  double loadWalletBalance({double defaultBalance = 100000.0}) {
    return _prefs.getDouble(_keyWalletBalance) ?? defaultBalance;
  }

  // --- Holdings Persistence ---
  Future<bool> saveHoldings(List<Map<String, dynamic>> holdingsJson) async {
    final rawJson = jsonEncode(holdingsJson);
    return await _prefs.setString(_keyHoldings, rawJson);
  }

  List<Map<String, dynamic>> loadHoldings() {
    final rawJson = _prefs.getString(_keyHoldings);
    if (rawJson == null) return [];
    final List<dynamic> decoded = jsonDecode(rawJson);
    return List<Map<String, dynamic>>.from(decoded);
  }

  // --- Orders Persistence ---
  Future<bool> saveOrders(List<Map<String, dynamic>> ordersJson) async {
    final rawJson = jsonEncode(ordersJson);
    return await _prefs.setString(_keyOrders, rawJson);
  }

  List<Map<String, dynamic>> loadOrders() {
    final rawJson = _prefs.getString(_keyOrders);
    if (rawJson == null) return [];
    final List<dynamic> decoded = jsonDecode(rawJson);
    return List<Map<String, dynamic>>.from(decoded);
  }
}