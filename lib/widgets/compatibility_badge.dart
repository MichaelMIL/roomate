import 'package:flutter/material.dart';

class CompatibilityBadge extends StatelessWidget {
  const CompatibilityBadge({super.key, required this.percent});

  final int percent;

  Color _color(BuildContext context) {
    if (percent >= 70) return const Color(0xFF2ECC71);
    if (percent >= 40) return const Color(0xFFF39C12);
    return const Color(0xFFE74C3C);
  }

  @override
  Widget build(BuildContext context) {
    final c = _color(context);
    return Container(
      width: 72,
      height: 72,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: c.withValues(alpha: 0.45),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
        border: Border.all(color: c.withValues(alpha: 0.4), width: 3),
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '$percent%',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: c,
                height: 1,
              ),
            ),
            Text(
              'match',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: c.withValues(alpha: 0.85),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
