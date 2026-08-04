import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/local_storage_service.dart';
import '../widgets/board_cell.dart';
import '../widgets/scoreboard_widget.dart';
import 'history_screen.dart';
import 'player_name_screen.dart';

class GameScreen extends StatefulWidget {
  final String player1;
  final String player2;

  const GameScreen({
    super.key,
    required this.player1,
    required this.player2,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  List<String> _board = List.filled(9, '');
  String _currentTurn = 'X';
  String _startingPlayer = 'X';

  int _xWins = 0;
  int _oWins = 0;
  int _ties = 0;

  bool _gameOver = false;
  List<int> _winningCells = [];

  final LocalStorageService _storageService = LocalStorageService();

  static const List<List<int>> _winCombos = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8],
    [0, 3, 6], [1, 4, 7], [2, 5, 8],
    [0, 4, 8], [2, 4, 6],
  ];

  String get _currentPlayerName =>
      _currentTurn == 'X' ? widget.player1 : widget.player2;

  Color get _currentColor => _currentTurn == 'X'
      ? const Color(0xFF4A90D9)
      : const Color(0xFFE05C5C);

  void _handleTap(int index) {
    if (_gameOver || _board[index].isNotEmpty) return;

    setState(() {
      _board[index] = _currentTurn;

      final winner = _checkWinner();
      if (winner != null) {
        _gameOver = true;
        _winningCells = winner;
        final winnerName = _currentPlayerName;
        if (_currentTurn == 'X') {
          _xWins++;
        } else {
          _oWins++;
        }
        _saveMatch(_currentTurn);
        WidgetsBinding.instance.addPostFrameCallback(
            (_) => _showResultDialog(winnerName, _currentTurn, false));
      } else if (_board.every((c) => c.isNotEmpty)) {
        _gameOver = true;
        _ties++;
        _saveMatch('Tie');
        WidgetsBinding.instance
            .addPostFrameCallback((_) => _showResultDialog('', '', true));
      } else {
        _currentTurn = _currentTurn == 'X' ? 'O' : 'X';
      }
    });
  }

  List<int>? _checkWinner() {
    for (final combo in _winCombos) {
      final a = _board[combo[0]];
      final b = _board[combo[1]];
      final c = _board[combo[2]];
      if (a.isNotEmpty && a == b && b == c) return combo;
    }
    return null;
  }

  Future<void> _saveMatch(String winner) async {
    try {
      await _storageService.saveMatch(MatchModel(
        player1: widget.player1,
        player2: widget.player2,
        winner: winner,
        board: List.from(_board),
        createdAt: DateTime.now(),
      ));
    } catch (e) {
      debugPrint('Local storage save error: $e');
    }
  }

  void _resetBoard() {
    setState(() {
      _board = List.filled(9, '');
      _gameOver = false;
      _winningCells = [];
      _currentTurn = _startingPlayer;
    });
  }

  void _switchStartingPlayer() {
    setState(() {
      _startingPlayer = _startingPlayer == 'X' ? 'O' : 'X';
      _board = List.filled(9, '');
      _gameOver = false;
      _winningCells = [];
      _currentTurn = _startingPlayer;
    });
    final name = _startingPlayer == 'X' ? widget.player1 : widget.player2;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$name ($_startingPlayer) goes first now'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2D2D44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showResultDialog(String winnerName, String symbol, bool isTie) {
    if (!mounted) return;
    final winColor = symbol == 'X'
        ? const Color(0xFF4A90D9)
        : symbol == 'O'
            ? const Color(0xFFE05C5C)
            : Colors.white54;

    showGeneralDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withAlpha(160),
      transitionDuration: const Duration(milliseconds: 300),
      transitionBuilder: (context, anim, secondaryAnim, child) => ScaleTransition(
        scale: CurvedAnimation(parent: anim, curve: Curves.easeOutBack),
        child: FadeTransition(opacity: anim, child: child),
      ),
      pageBuilder: (context, anim, secondaryAnim) => Center(
        child: Material(
          color: Colors.transparent,
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 32),
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: const Color(0xFF1E1E32),
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: winColor.withAlpha(100), width: 1.5),
              boxShadow: [
                BoxShadow(
                  color: winColor.withAlpha(60),
                  blurRadius: 30,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Icon
                Container(
                  width: 72,
                  height: 72,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: winColor.withAlpha(30),
                    border: Border.all(color: winColor.withAlpha(120), width: 2),
                  ),
                  child: Center(
                    child: Text(
                      isTie ? '🤝' : '🏆',
                      style: const TextStyle(fontSize: 34),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isTie ? "It's a Tie!" : '$winnerName Wins!',
                  style: TextStyle(
                    color: isTie ? Colors.white : winColor,
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 8),
                Text(
                  isTie
                      ? 'A perfectly balanced game.'
                      : 'Well played, $winnerName!',
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 28),
                SizedBox(
                  width: double.infinity,
                  child: _DialogButton(
                    label: 'Play Again',
                    color: winColor,
                    onTap: () {
                      Navigator.pop(context);
                      _resetBoard();
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _changePlayerNames() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (context, anim, secondaryAnim) => const PlayerNameScreen(),
        transitionsBuilder: (context, anim, secondaryAnim, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 300),
      ),
    );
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
              // App bar row
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit_rounded,
                          color: Colors.white54, size: 22),
                      tooltip: 'Change Names',
                      onPressed: _changePlayerNames,
                    ),
                    const Spacer(),
                    const Text(
                      'Tic Tac Toe',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.5,
                      ),
                    ),
                    const Spacer(),
                    IconButton(
                      icon: const Icon(Icons.history_rounded,
                          color: Colors.white54, size: 22),
                      tooltip: 'Match History',
                      onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const HistoryScreen()),
                      ),
                    ),
                  ],
                ),
              ),

              Expanded(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  child: Column(
                    children: [
                      const SizedBox(height: 8),

                      // Scoreboard
                      ScoreboardWidget(
                        player1: widget.player1,
                        player2: widget.player2,
                        xWins: _xWins,
                        oWins: _oWins,
                        ties: _ties,
                        currentTurn: _gameOver ? '' : _currentTurn,
                      ),

                      const SizedBox(height: 20),

                      // Turn indicator
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        child: _gameOver
                            ? const SizedBox(
                                key: ValueKey('done'), height: 36)
                            : _TurnIndicator(
                                key: ValueKey(_currentTurn),
                                name: _currentPlayerName,
                                symbol: _currentTurn,
                                color: _currentColor,
                              ),
                      ),

                      const SizedBox(height: 16),

                      // Board
                      AspectRatio(
                        aspectRatio: 1,
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 3,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemCount: 9,
                          itemBuilder: (context, index) => BoardCell(
                            value: _board[index],
                            isWinningCell: _winningCells.contains(index),
                            onTap: () => _handleTap(index),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      // Controls
                      Row(
                        children: [
                          Expanded(
                            child: _ControlButton(
                              label: 'Reset',
                              icon: Icons.refresh_rounded,
                              onTap: _resetBoard,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ControlButton(
                              label: 'Switch\nStarter',
                              icon: Icons.swap_horiz_rounded,
                              onTap: _switchStartingPlayer,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _ControlButton(
                              label: 'History',
                              icon: Icons.history_rounded,
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(
                                    builder: (_) => const HistoryScreen()),
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Turn indicator pill
class _TurnIndicator extends StatelessWidget {
  final String name;
  final String symbol;
  final Color color;

  const _TurnIndicator({
    super.key,
    required this.name,
    required this.symbol,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
      decoration: BoxDecoration(
        color: color.withAlpha(25),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: color.withAlpha(100)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 28,
            height: 28,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: color.withAlpha(40),
              border: Border.all(color: color, width: 1.5),
            ),
            child: Center(
              child: Text(
                symbol,
                style: TextStyle(
                    color: color,
                    fontSize: 13,
                    fontWeight: FontWeight.bold),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            "$name's turn",
            style: TextStyle(
              color: color,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _ControlButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _ControlButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(10),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withAlpha(20)),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white60, size: 22),
            const SizedBox(height: 5),
            Text(
              label,
              style: const TextStyle(
                  color: Colors.white54,
                  fontSize: 11,
                  fontWeight: FontWeight.w500),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DialogButton extends StatelessWidget {
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _DialogButton({
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 50,
        decoration: BoxDecoration(
          color: color.withAlpha(200),
          borderRadius: BorderRadius.circular(14),
          boxShadow: [
            BoxShadow(
              color: color.withAlpha(80),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: Text(
            label,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }
}
