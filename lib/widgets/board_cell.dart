import 'package:flutter/material.dart';

class BoardCell extends StatelessWidget {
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
  Widget build(BuildContext context) {
    final color = value == 'X'
        ? const Color(0xFF4A90D9)
        : value == 'O'
            ? const Color(0xFFE05C5C)
            : Colors.transparent;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: isWinningCell
              ? color.withAlpha(51)
              : Colors.white.withAlpha(13),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isWinningCell ? color : Colors.white24,
            width: isWinningCell ? 2.5 : 1.5,
          ),
        ),
        child: Center(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: value.isEmpty
                ? const SizedBox.shrink()
                : Text(
                    value,
                    key: ValueKey(value),
                    style: TextStyle(
                      fontSize: 48,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}
