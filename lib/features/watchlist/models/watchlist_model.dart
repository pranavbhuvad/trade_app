import 'dart:convert';

class WatchlistModel {
  final String id;
  final String name;
  final List<String> symbols;

  const WatchlistModel({
    required this.id,
    required this.name,
    required this.symbols,
  });

  WatchlistModel copyWith({
    String? id,
    String? name,
    List<String>? symbols,
  }) {
    return WatchlistModel(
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

  factory WatchlistModel.fromMap(Map<String, dynamic> map) {
    return WatchlistModel(
      id: map['id'] as String,
      name: map['name'] as String,
      symbols: List<String>.from(map['symbols'] as List),
    );
  }

  String toJson() => json.encode(toMap());

  factory WatchlistModel.fromJson(String source) =>
      WatchlistModel.fromMap(json.decode(source) as Map<String, dynamic>);
}