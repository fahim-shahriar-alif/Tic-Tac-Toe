import 'dart:convert';

class MatchModel {
  final String? id;
  final String player1;
  final String player2;
  final String winner; // "X" | "O" | "Tie"
  final List<String> board; // length 9
  final DateTime createdAt;

  MatchModel({
    this.id,
    required this.player1,
    required this.player2,
    required this.winner,
    required this.board,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'player1': player1,
      'player2': player2,
      'winner': winner,
      'board': board,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory MatchModel.fromMap(Map<String, dynamic> map) {
    return MatchModel(
      id: map['id'] as String?,
      player1: map['player1'] ?? '',
      player2: map['player2'] ?? '',
      winner: map['winner'] ?? '',
      board: List<String>.from(map['board'] ?? List.filled(9, '')),
      createdAt: DateTime.tryParse(map['createdAt'] ?? '') ?? DateTime.now(),
    );
  }

  String toJson() => jsonEncode(toMap());

  factory MatchModel.fromJson(String source) =>
      MatchModel.fromMap(jsonDecode(source) as Map<String, dynamic>);
}
