// File: cfagard_mobile/lib/ui/widgets/confidence_bar.dart
import 'package:flutter/material.dart';

class ConfidenceBar extends StatelessWidget {
  final double score;

  const ConfidenceBar({super.key, required this.score});

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0.0, 1.0);
    final percent = (clamped * 100).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: clamped,
          minHeight: 10,
          borderRadius: BorderRadius.circular(10),
        ),
        const SizedBox(height: 8),
        Text('$percent %'),
      ],
    );
  }
}
