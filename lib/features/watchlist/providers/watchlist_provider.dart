import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../core/constants/app_stocks.dart';
import '../models/watchlist_model.dart';

final sharedPreferencesProvider = Provider<SharedPreferences>((ref) {
  throw UnimplementedError('Initialize sharedPreferencesProvider in main.dart');
});

class WatchlistState {
  final List<Watchlist> watchlists;
  final String activeWatchlistId;

  WatchlistState({
    required this.watchlists,
    required this.activeWatchlistId,
  });

  Watchlist? get activeWatchlist {
    try {
      return watchlists.firstWhere((w) => w.id == activeWatchlistId);
    } catch (_) {
      return watchlists.isNotEmpty ? watchlists.first : null;
    }
  }

  WatchlistState copyWith({
    List<Watchlist>? watchlists,
    String? activeWatchlistId,
  }) {
    return WatchlistState(
      watchlists: watchlists ?? this.watchlists,
      activeWatchlistId: activeWatchlistId ?? this.activeWatchlistId,
    );
  }
}

class WatchlistNotifier extends StateNotifier<WatchlistState> {
  final SharedPreferences _prefs;
  static const String _storageKey = 'key_user_watchlists_v1';

  WatchlistNotifier(this._prefs)
      : super(WatchlistState(watchlists: [], activeWatchlistId: '')) {
    _loadWatchlists();
  }

  void _loadWatchlists() {
    final rawJson = _prefs.getString(_storageKey);
    if (rawJson != null) {
      final List<dynamic> decoded = jsonDecode(rawJson);
      final loaded = decoded.map((item) => Watchlist.fromMap(item)).toList();
      if (loaded.isNotEmpty) {
        state = WatchlistState(
          watchlists: loaded,
          activeWatchlistId: loaded.first.id,
        );
        return;
      }
    }

    // Default initial watchlist if local storage is empty
    final defaultWatchlist = Watchlist(
      id: 'default_1',
      name: 'Main Watchlist',
      symbols: ['RELIANCE', 'TCS', 'INFY', 'HDFCBANK', 'SBIN'],
    );
    state = WatchlistState(
      watchlists: [defaultWatchlist],
      activeWatchlistId: defaultWatchlist.id,
    );
    _saveToPrefs();
  }

  Future<void> _saveToPrefs() async {
    final rawList = state.watchlists.map((w) => w.toMap()).toList();
    await _prefs.setString(_storageKey, jsonEncode(rawList));
  }

  void selectWatchlist(String id) {
    state = state.copyWith(activeWatchlistId: id);
  }

  void createWatchlist(String name) {
    if (name.trim().isEmpty) return;
    final newWatchlist = Watchlist(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name.trim(),
      symbols: [],
    );
    state = state.copyWith(
      watchlists: [...state.watchlists, newWatchlist],
      activeWatchlistId: newWatchlist.id,
    );
    _saveToPrefs();
  }

  void renameWatchlist(String id, String newName) {
    if (newName.trim().isEmpty) return;
    final updated = state.watchlists.map((w) {
      return w.id == id ? w.copyWith(name: newName.trim()) : w;
    }).toList();
    state = state.copyWith(watchlists: updated);
    _saveToPrefs();
  }

  void deleteWatchlist(String id) {
    if (state.watchlists.length <= 1) return; // Prevent deleting last remaining watchlist
    final updated = state.watchlists.where((w) => w.id != id).toList();
    state = state.copyWith(
      watchlists: updated,
      activeWatchlistId: updated.first.id,
    );
    _saveToPrefs();
  }

  void addStockToActive(String symbol) {
    final active = state.activeWatchlist;
    if (active == null || active.symbols.contains(symbol)) return;

    final updatedSymbols = [...active.symbols, symbol];
    _updateActiveSymbols(updatedSymbols);
  }

  void removeStockFromActive(String symbol) {
    final active = state.activeWatchlist;
    if (active == null) return;

    final updatedSymbols = active.symbols.where((s) => s != symbol).toList();
    _updateActiveSymbols(updatedSymbols);
  }

  void reorderActiveStocks(int oldIndex, int newIndex) {
    final active = state.activeWatchlist;
    if (active == null) return;

    final updatedSymbols = List<String>.from(active.symbols);
    final item = updatedSymbols.removeAt(oldIndex);
    updatedSymbols.insert(newIndex, item);
    _updateActiveSymbols(updatedSymbols);
  }

  void _updateActiveSymbols(List<String> newSymbols) {
    final updatedWatchlists = state.watchlists.map((w) {
      return w.id == state.activeWatchlistId
          ? w.copyWith(symbols: newSymbols)
          : w;
    }).toList();

    state = state.copyWith(watchlists: updatedWatchlists);
    _saveToPrefs();
  }
}

final watchlistProvider =
    StateNotifierProvider<WatchlistNotifier, WatchlistState>((ref) {
  final prefs = ref.watch(sharedPreferencesProvider);
  return WatchlistNotifier(prefs);
});