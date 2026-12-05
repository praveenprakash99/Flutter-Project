import 'package:flutter/material.dart';

/// Displays one multiple-choice answer option with locked feedback states.
class OptionTile extends StatelessWidget {
  const OptionTile({
    super.key,
    required this.index,
    required this.text,
    required this.isSelected,
    required this.isCorrect,
    required this.isRevealed,
    required this.onTap,
  });

  final int index;
  final String text;
  final bool isSelected;
  final bool isCorrect;
  final bool isRevealed;
  final VoidCallback? onTap;

  static const List<String> _labels = ['A', 'B', 'C', 'D'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    Color backgroundColor = const Color(0xFF131B33);
    Color borderColor = Colors.white.withValues(alpha: 0.10);
    Color badgeBg = const Color(0xFF1D2747);
    Color badgeText = Colors.white70;
    IconData? trailingIcon;
    Color? trailingColor;

    if (isRevealed) {
      if (isCorrect) {
        backgroundColor = const Color(0xFF064E3B).withValues(alpha: 0.45);
        borderColor = const Color(0xFF10B981);
        badgeBg = const Color(0xFF10B981);
        badgeText = Colors.white;
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = const Color(0xFF34D399);
      } else if (isSelected && !isCorrect) {
        backgroundColor = const Color(0xFF7F1D1D).withValues(alpha: 0.45);
        borderColor = const Color(0xFFEF4444);
        badgeBg = const Color(0xFFEF4444);
        badgeText = Colors.white;
        trailingIcon = Icons.cancel_rounded;
        trailingColor = const Color(0xFFF87171);
      } else {
        backgroundColor = const Color(0xFF131B33).withValues(alpha: 0.65);
      }
    } else if (isSelected) {
      backgroundColor = theme.colorScheme.primary.withValues(alpha: 0.22);
      borderColor = theme.colorScheme.primary;
      badgeBg = theme.colorScheme.primary;
      badgeText = Colors.white;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: isRevealed ? null : onTap,
          borderRadius: BorderRadius.circular(16),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            constraints: const BoxConstraints(minHeight: 58),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: borderColor, width: 1.5),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Container(
                  width: 34,
                  height: 34,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    _labels[index.clamp(0, 3)],
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      color: Colors.white,
                    ).copyWith(color: badgeText),
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    text,
                    softWrap: true,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: Colors.white,
                      fontWeight: isSelected || (isRevealed && isCorrect)
                          ? FontWeight.w600
                          : FontWeight.w400,
                      height: 1.35,
                    ),
                  ),
                ),
                if (trailingIcon != null) ...[
                  const SizedBox(width: 10),
                  Icon(trailingIcon, color: trailingColor, size: 22),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
