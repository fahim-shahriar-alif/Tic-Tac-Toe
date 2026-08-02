import 'package:flutter/material.dart';

class ScoreboardWidget extends StatelessWidget {
  final String player1;
  final String player2;
  final int xWins;
  final int oWins;
  final int ties;

  const ScoreboardWidget({
    super.key,
    required this.player1,
    required this.player2,
    required this.xWins,
    required this.oWins,
    required this.ties,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(13),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white12),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          _ScoreItem(
            label: player1,
            sublabel: 'X',
            score: xWins,
            color: const Color(0xFF4A90D9),
          ),
          _Divider(),
          _ScoreItem(
            label: 'Ties',
            sublabel: '',
            score: ties,
            color: Colors.white60,
          ),
          _Divider(),
          _ScoreItem(
            label: player2,
            sublabel: 'O',
            score: oWins,
            color: const Color(0xFFE05C5C),
          ),
        ],
      ),
    );
  }
}

class _ScoreItem extends StatelessWidget {
  final String label;
  final String sublabel;
  final int score;
  final Color color;

  const _ScoreItem({
    required this.label,
    required this.sublabel,
    required this.score,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        if (sublabel.isNotEmpty)
          Text(
            '($sublabel)',
            style: TextStyle(color: color, fontSize: 11),
          ),
        const SizedBox(height: 4),
        Text(
          '$score',
          style: TextStyle(
            color: color,
            fontSize: 28,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}

class _Divider extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 40,
      width: 1,
      color: Colors.white12,
    );
  }
}
