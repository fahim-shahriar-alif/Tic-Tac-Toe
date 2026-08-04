import 'package:flutter/material.dart';

class BoardCell extends StatefulWidget {
  final String value; // '', 'X', or 'O'
  final VoidCallback? onTap;
  final bool isWinningCell;

  const BoardCell({
    super.key,
    required this.value,
    this.onTap,
    this.isWinningCell = false,
  });

  @override
  State<BoardCell> createState() => _BoardCellState();
}

class _BoardCellState extends State<BoardCell>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scaleAnim;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 140),
    );
    _scaleAnim = Tween<double>(begin: 1.0, end: 0.88).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut),
    );
  }

  @override
  void didUpdateWidget(covariant BoardCell oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Pop animation when a value is placed
    if (oldWidget.value.isEmpty && widget.value.isNotEmpty) {
      _ctrl.forward().then((_) => _ctrl.reverse());
    }
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color symbolColor = widget.value == 'X'
        ? const Color(0xFF4A90D9)
        : widget.value == 'O'
            ? const Color(0xFFE05C5C)
            : Colors.transparent;

    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _scaleAnim,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          decoration: BoxDecoration(
            color: widget.isWinningCell
                ? symbolColor.withAlpha(40)
                : Colors.white.withAlpha(12),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: widget.isWinningCell ? symbolColor : Colors.white.withAlpha(30),
              width: widget.isWinningCell ? 2.5 : 1.5,
            ),
            boxShadow: widget.isWinningCell
                ? [
                    BoxShadow(
                      color: symbolColor.withAlpha(80),
                      blurRadius: 16,
                      spreadRadius: 1,
                    )
                  ]
                : [],
          ),
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              switchInCurve: Curves.elasticOut,
              transitionBuilder: (child, anim) => ScaleTransition(
                scale: anim,
                child: child,
              ),
              child: widget.value.isEmpty
                  ? const SizedBox.shrink(key: ValueKey('empty'))
                  : Text(
                      widget.value,
                      key: ValueKey(widget.value),
                      style: TextStyle(
                        fontSize: 44,
                        fontWeight: FontWeight.w800,
                        color: symbolColor,
                        shadows: [
                          Shadow(
                            color: symbolColor.withAlpha(120),
                            blurRadius: 12,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
