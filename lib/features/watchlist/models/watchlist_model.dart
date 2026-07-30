import 'dart:convert';

class Watchlist {
  final String id;
  final String name;
  final List<String> symbols;

  Watchlist({
    required this.id,
    required this.name,
    required this.symbols,
  });

  Watchlist copyWith({
    String? id,
    String? name,
    List<String>? symbols,
  }) {
    return Watchlist(
      id: id ?? this.id,
      name: name ?? this.name,
      symbols: symbols ?? this.symbols,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'symbols': symbols,
    };
  }

  factory Watchlist.fromMap(Map<String, dynamic> map) {
    return Watchlist(
      id: map['id'] as String,
      name: map['name'] as String,
      symbols: List<String>.from(map['symbols'] as List),
    );
  }

  String toJson() => json.encode(toMap());

  factory Watchlist.fromJson(String source) =>
      Watchlist.fromMap(json.decode(source) as Map<String, dynamic>);
}