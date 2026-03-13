// File: cfagard_mobile/lib/ui/widgets/verdict_badge.dart
import 'package:flutter/material.dart';

class VerdictBadge extends StatelessWidget {
  final String verdict;

  const VerdictBadge({super.key, required this.verdict});

  Color _backgroundColor() {
    switch (verdict) {
      case 'AUTHENTIQUE':
        return const Color(0xFF388E3C);
      case 'FALSIFIE':
        return const Color(0xFFD32F2F);
      default:
        return const Color(0xFFF57C00);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
      decoration: BoxDecoration(
        color: _backgroundColor(),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        verdict,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 30,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
