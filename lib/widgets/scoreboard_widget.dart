import 'package:flutter/material.dart';

class ScoreboardWidget extends StatelessWidget {
  final String player1;
  final String player2;
  final int xWins;
  final int oWins;
  final int ties;
  final String currentTurn; // 'X' or 'O'

  const ScoreboardWidget({
    super.key,
    required this.player1,
    required this.player2,
    required this.xWins,
    required this.oWins,
    required this.ties,
    required this.currentTurn,
  });

  @override
  Widget build(BuildContext context) {
    final p1Active = currentTurn == 'X';
    final p2Active = currentTurn == 'O';

    return Row(
      children: [
        // Player 1
        Expanded(
          child: _PlayerScoreCard(
            name: player1,
            symbol: 'X',
            score: xWins,
            color: const Color(0xFF4A90D9),
            isActive: p1Active,
          ),
        ),
        const SizedBox(width: 10),
        // Ties (center)
        _TiesCard(ties: ties),
        const SizedBox(width: 10),
        // Player 2
        Expanded(
          child: _PlayerScoreCard(
            name: player2,
            symbol: 'O',
            score: oWins,
            color: const Color(0xFFE05C5C),
            isActive: p2Active,
          ),
        ),
      ],
    );
  }
}

class _PlayerScoreCard extends StatelessWidget {
  final String name;
  final String symbol;
  final int score;
  final Color color;
  final bool isActive;

  const _PlayerScoreCard({
    required this.name,
    required this.symbol,
    required this.score,
    required this.color,
    required this.isActive,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
      decoration: BoxDecoration(
        color: isActive ? color.withAlpha(30) : Colors.white.withAlpha(10),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isActive ? color.withAlpha(160) : Colors.white.withAlpha(20),
          width: isActive ? 2 : 1,
        ),
        boxShadow: isActive
            ? [
                BoxShadow(
                  color: color.withAlpha(60),
                  blurRadius: 12,
                  spreadRadius: 0,
                )
              ]
            : [],
      ),
      child: Column(
        children: [
          // Symbol + name row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                symbol,
                style: TextStyle(
                  color: color,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  name,
                  style: TextStyle(
                    color: isActive ? Colors.white : Colors.white60,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Score
          AnimatedDefaultTextStyle(
            duration: const Duration(milliseconds: 300),
            style: TextStyle(
              color: color,
              fontSize: isActive ? 34 : 28,
              fontWeight: FontWeight.w800,
            ),
            child: Text('$score'),
          ),
          // Active indicator
          const SizedBox(height: 4),
          AnimatedOpacity(
            opacity: isActive ? 1.0 : 0.0,
            duration: const Duration(milliseconds: 300),
            child: Container(
              width: 24,
              height: 3,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TiesCard extends StatelessWidget {
  final int ties;

  const _TiesCard({required this.ties});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 60,
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withAlpha(20)),
      ),
      child: Column(
        children: [
          const Text(
            'TIE',
            style: TextStyle(
              color: Colors.white38,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 1,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '$ties',
            style: const TextStyle(
              color: Colors.white54,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 7),
        ],
      ),
    );
  }
}
