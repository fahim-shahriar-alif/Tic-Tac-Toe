import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/match_model.dart';
import '../services/local_storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late Future<List<MatchModel>> _matchesFuture;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() {
    setState(() {
      _matchesFuture = LocalStorageService().loadMatches();
    });
  }

  Future<void> _clearHistory() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF1E1E32),
        shape:
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Clear History',
            style:
                TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
        content: const Text('Delete all match history? This cannot be undone.',
            style: TextStyle(color: Colors.white60)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child:
                const Text('Cancel', style: TextStyle(color: Colors.white38)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFE05C5C),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10)),
            ),
            child: const Text('Delete All'),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await LocalStorageService().clearHistory();
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF0F0F1A), Color(0xFF1A1A2E), Color(0xFF16213E)],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App bar
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back_ios_rounded,
                          color: Colors.white70, size: 20),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'Match History',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline_rounded,
                          color: Colors.white38, size: 22),
                      tooltip: 'Clear history',
                      onPressed: _clearHistory,
                    ),
                  ],
                ),
              ),

              // Body
              Expanded(
                child: FutureBuilder<List<MatchModel>>(
                  future: _matchesFuture,
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(
                            color: Color(0xFF4A90D9)),
                      );
                    }
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Failed to load history.',
                          style:
                              const TextStyle(color: Colors.white54),
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    final matches = snapshot.data ?? [];

                    if (matches.isEmpty) {
                      return Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: Colors.white.withAlpha(10),
                              ),
                              child: const Icon(Icons.history_rounded,
                                  color: Colors.white24, size: 40),
                            ),
                            const SizedBox(height: 16),
                            const Text(
                              'No matches yet',
                              style: TextStyle(
                                  color: Colors.white54,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600),
                            ),
                            const SizedBox(height: 6),
                            const Text(
                              'Play a game to see history here.',
                              style: TextStyle(
                                  color: Colors.white30, fontSize: 14),
                            ),
                          ],
                        ),
                      );
                    }

                    return RefreshIndicator(
                      onRefresh: () async => _load(),
                      color: const Color(0xFF4A90D9),
                      backgroundColor: const Color(0xFF2D2D44),
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                        itemCount: matches.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _MatchCard(match: matches[index], index: index),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchCard extends StatelessWidget {
  final MatchModel match;
  final int index;

  const _MatchCard({required this.match, required this.index});

  @override
  Widget build(BuildContext context) {
    final isTie = match.winner == 'Tie';
    final winnerName = match.winner == 'X'
        ? match.player1
        : match.winner == 'O'
            ? match.player2
            : null;

    final Color accentColor = match.winner == 'X'
        ? const Color(0xFF4A90D9)
        : match.winner == 'O'
            ? const Color(0xFFE05C5C)
            : Colors.white38;

    final dateStr = DateFormat('MMM d, yyyy  •  h:mm a')
        .format(match.createdAt.toLocal());

    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withAlpha(8),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: accentColor.withAlpha(60)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
            child: Row(
              children: [
                // Match number
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: accentColor.withAlpha(25),
                    shape: BoxShape.circle,
                    border: Border.all(color: accentColor.withAlpha(80)),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: accentColor,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                // Players
                Expanded(
                  child: Row(
                    children: [
                      _PlayerChip(
                        name: match.player1,
                        symbol: 'X',
                        color: const Color(0xFF4A90D9),
                        isWinner: match.winner == 'X',
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8),
                        child: Text(
                          'vs',
                          style: TextStyle(
                              color: Colors.white.withAlpha(40),
                              fontSize: 12),
                        ),
                      ),
                      _PlayerChip(
                        name: match.player2,
                        symbol: 'O',
                        color: const Color(0xFFE05C5C),
                        isWinner: match.winner == 'O',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Divider
          Divider(
              height: 1,
              color: Colors.white.withAlpha(12),
              indent: 16,
              endIndent: 16),

          // Bottom section
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 14),
            child: Row(
              children: [
                // Mini board
                _MiniBoardWidget(board: match.board),
                const SizedBox(width: 14),
                // Result + date
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Result badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 10, vertical: 5),
                        decoration: BoxDecoration(
                          color: accentColor.withAlpha(30),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                              color: accentColor.withAlpha(80)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isTie ? '🤝' : '🏆',
                              style: const TextStyle(fontSize: 13),
                            ),
                            const SizedBox(width: 5),
                            Flexible(
                              child: Text(
                                isTie
                                    ? 'Tie'
                                    : '${winnerName ?? ''} wins',
                                style: TextStyle(
                                  color: accentColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        dateStr,
                        style: const TextStyle(
                            color: Colors.white30, fontSize: 11),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PlayerChip extends StatelessWidget {
  final String name;
  final String symbol;
  final Color color;
  final bool isWinner;

  const _PlayerChip({
    required this.name,
    required this.symbol,
    required this.color,
    required this.isWinner,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: color.withAlpha(isWinner ? 50 : 20),
            shape: BoxShape.circle,
            border: Border.all(
                color: color.withAlpha(isWinner ? 200 : 80), width: 1.5),
          ),
          child: Center(
            child: Text(symbol,
                style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.bold)),
          ),
        ),
        const SizedBox(width: 5),
        Text(
          name,
          style: TextStyle(
            color: isWinner ? Colors.white : Colors.white60,
            fontSize: 13,
            fontWeight: isWinner ? FontWeight.w700 : FontWeight.w400,
          ),
        ),
        if (isWinner) ...[
          const SizedBox(width: 3),
          Text('👑', style: const TextStyle(fontSize: 11)),
        ],
      ],
    );
  }
}

class _MiniBoardWidget extends StatelessWidget {
  final List<String> board;

  const _MiniBoardWidget({required this.board});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      height: 84,
      child: GridView.builder(
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3,
          crossAxisSpacing: 3,
          mainAxisSpacing: 3,
        ),
        itemCount: 9,
        itemBuilder: (context, i) {
          final val = i < board.length ? board[i] : '';
          final color = val == 'X'
              ? const Color(0xFF4A90D9)
              : val == 'O'
                  ? const Color(0xFFE05C5C)
                  : Colors.transparent;
          return Container(
            decoration: BoxDecoration(
              color: val.isNotEmpty
                  ? color.withAlpha(20)
                  : Colors.white.withAlpha(8),
              borderRadius: BorderRadius.circular(5),
              border: Border.all(
                  color: val.isNotEmpty
                      ? color.withAlpha(60)
                      : Colors.white.withAlpha(15)),
            ),
            child: Center(
              child: Text(
                val,
                style: TextStyle(
                  color: color,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
