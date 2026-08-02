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
  // Board: 9 cells, '' = empty, 'X' or 'O'
  List<String> _board = List.filled(9, '');

  // 'X' always maps to player1, 'O' to player2
  String _currentTurn = 'X';
  String _startingPlayer = 'X'; // who goes first next reset

  int _xWins = 0;
  int _oWins = 0;
  int _ties = 0;

  bool _gameOver = false;
  String _statusMessage = '';
  List<int> _winningCells = [];

  final LocalStorageService _storageService = LocalStorageService();

  // Win combinations
  static const List<List<int>> _winCombos = [
    [0, 1, 2], [3, 4, 5], [6, 7, 8], // rows
    [0, 3, 6], [1, 4, 7], [2, 5, 8], // cols
    [0, 4, 8], [2, 4, 6],             // diags
  ];

  @override
  void initState() {
    super.initState();
    _updateStatus();
  }

  void _updateStatus() {
    if (!_gameOver) {
      final name = _currentTurn == 'X' ? widget.player1 : widget.player2;
      _statusMessage = "$name's turn ($_currentTurn)";
    }
  }

  void _handleTap(int index) {
    if (_gameOver || _board[index].isNotEmpty) return;

    setState(() {
      _board[index] = _currentTurn;

      final winner = _checkWinner();
      if (winner != null) {
        _gameOver = true;
        _winningCells = winner;
        final winnerName = _currentTurn == 'X' ? widget.player1 : widget.player2;
        _statusMessage = '$winnerName ($_currentTurn) wins! 🎉';
        if (_currentTurn == 'X') {
          _xWins++;
        } else {
          _oWins++;
        }
        _saveMatch(_currentTurn);
        WidgetsBinding.instance.addPostFrameCallback((_) => _showResultDialog(winnerName, false));
      } else if (_board.every((c) => c.isNotEmpty)) {
        _gameOver = true;
        _statusMessage = "It's a tie! 🤝";
        _ties++;
        _saveMatch('Tie');
        WidgetsBinding.instance.addPostFrameCallback((_) => _showResultDialog('', true));
      } else {
        _currentTurn = _currentTurn == 'X' ? 'O' : 'X';
        _updateStatus();
      }
    });
  }

  List<int>? _checkWinner() {
    for (final combo in _winCombos) {
      final a = _board[combo[0]];
      final b = _board[combo[1]];
      final c = _board[combo[2]];
      if (a.isNotEmpty && a == b && b == c) {
        return combo;
      }
    }
    return null;
  }

  Future<void> _saveMatch(String winner) async {
    try {
      await _storageService.saveMatch(
        MatchModel(
          player1: widget.player1,
          player2: widget.player2,
          winner: winner,
          board: List.from(_board),
          createdAt: DateTime.now(),
        ),
      );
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
      _updateStatus();
    });
  }

  void _switchStartingPlayer() {
    setState(() {
      _startingPlayer = _startingPlayer == 'X' ? 'O' : 'X';
      _board = List.filled(9, '');
      _gameOver = false;
      _winningCells = [];
      _currentTurn = _startingPlayer;
      _updateStatus();
    });

    final starterName = _startingPlayer == 'X' ? widget.player1 : widget.player2;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$starterName ($_startingPlayer) goes first now'),
        behavior: SnackBarBehavior.floating,
        backgroundColor: const Color(0xFF2D2D44),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showResultDialog(String winnerName, bool isTie) {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => AlertDialog(
        backgroundColor: const Color(0xFF2D2D44),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          isTie ? "It's a Tie! 🤝" : '$winnerName Wins! 🎉',
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          textAlign: TextAlign.center,
        ),
        content: Text(
          isTie
              ? 'No winner this round.'
              : '${isTie ? "" : winnerName} played brilliantly!',
          style: const TextStyle(color: Colors.white70),
          textAlign: TextAlign.center,
        ),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _resetBoard();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A90D9),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Play Again'),
          ),
        ],
      ),
    );
  }

  void _changePlayerNames() {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const PlayerNameScreen()),
    );
  }

  void _openHistory() {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => const HistoryScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1A1A2E),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: const Text(
          'Tic Tac Toe',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.history, color: Colors.white70),
            tooltip: 'Match History',
            onPressed: _openHistory,
          ),
        ],
      ),
      body: SafeArea(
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
              ),

              const SizedBox(height: 24),

              // Status
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                child: Text(
                  _statusMessage,
                  key: ValueKey(_statusMessage),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 20),

              // Board
              AspectRatio(
                aspectRatio: 1,
                child: GridView.builder(
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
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

              const SizedBox(height: 24),

              // Controls
              Row(
                children: [
                  Expanded(
                    child: _ControlButton(
                      label: 'Reset Board',
                      icon: Icons.refresh,
                      onTap: _resetBoard,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ControlButton(
                      label: 'Switch Starter',
                      icon: Icons.swap_horiz,
                      onTap: _switchStartingPlayer,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _ControlButton(
                      label: 'Change Names',
                      icon: Icons.edit,
                      onTap: _changePlayerNames,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),
            ],
          ),
        ),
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
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white.withAlpha(13),
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.white12),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white70, size: 22),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(color: Colors.white60, fontSize: 11),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
