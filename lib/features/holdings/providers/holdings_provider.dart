import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../watchlist/providers/watchlist_provider.dart';
import '../models/holding_model.dart';

enum HoldingsSortType { pnl, symbol, currentValue }

class HoldingsNotifier extends StateNotifier<List<HoldingModel>> {
  final SharedPreferences _prefs;
  static const String _storageKey = 'key_user_holdings_v1';

  HoldingsNotifier(this._prefs) : super([]) {
    _loadHoldings();
  }

  void _loadHoldings() {
    final rawJson = _prefs.getString(_storageKey);
    if (rawJson != null) {
      final List<dynamic> decoded = jsonDecode(rawJson);
      state = decoded.map((item) => HoldingModel.fromMap(item)).toList();
    } else {
      // Default demo holdings on clean launch
      state = [
        HoldingModel(symbol: 'RELIANCE', quantity: 10, avgCost: 2850.00),
        HoldingModel(symbol: 'TCS', quantity: 5, avgCost: 3750.00),
        HoldingModel(symbol: 'INFY', quantity: 15, avgCost: 1480.00),
      ];
      _saveToPrefs();
    }
  }

  Future<void> _saveToPrefs() async {
    final rawList = state.map((h) => h.toMap()).toList();
    await _prefs.setString(_storageKey, jsonEncode(rawList));
  }

  /// Calculates weighted average buy price or updates holding position upon trade execution
  void recordTrade({
    required String symbol,
    required int quantity,
    required double price,
    required bool isBuy,
  }) {
    final existingIndex = state.indexWhere((h) => h.symbol == symbol);

    if (isBuy) {
      if (existingIndex >= 0) {
        final existing = state[existingIndex];
        final totalOldValue = existing.quantity * existing.avgCost;
        final totalNewValue = quantity * price;
        final newQty = existing.quantity + quantity;
        final newAvg = (totalOldValue + totalNewValue) / newQty;

        final updatedList = List<HoldingModel>.from(state);
        updatedList[existingIndex] = existing.copyWith(
          quantity: newQty,
          avgCost: double.parse(newAvg.toStringAsFixed(2)),
        );
        state = updatedList;
      } else {
        state = [
          ...state,
          HoldingModel(symbol: symbol, quantity: quantity, avgCost: price),
        ];
      }
    } else {
      // Sell Order Logic
      if (existingIndex >= 0) {
        final existing = state[existingIndex];
        final newQty = existing.quantity - quantity;

        final updatedList = List<HoldingModel>.from(state);
        if (newQty <= 0) {
          updatedList.removeAt(existingIndex); // Remove position if quantity drops to 0
        } else {
          updatedList[existingIndex] = existing.copyWith(quantity: newQty);
        }
        state = updatedList;
      }
    }

    _saveToPrefs();
  }
}

final holdingsProvider =
    StateNotifierProvider<HoldingsNotifier, List<HoldingModel>>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return HoldingsNotifier(prefs);
});

final holdingsSortProvider =
    StateProvider<HoldingsSortType>((ref) => HoldingsSortType.pnl);