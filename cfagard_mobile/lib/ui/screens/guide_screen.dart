// File: cfagard_mobile/lib/ui/screens/guide_screen.dart
import 'package:flutter/material.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Guide CFA-GARD')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: const [
          _GuideSection(
            title: 'Comment photographier un billet',
            content:
                'Utilisez une bonne luminosité, évitez les ombres, gardez l\'appareil stable et photographiez le billet à plat avec un angle droit.',
          ),
          _GuideSection(
            title: 'Dénominations supportées',
            content: '500, 1000, 2000, 5000, 10000 FCFA.',
          ),
          _GuideSection(
            title: 'Comprendre le résultat',
            content:
                'Le verdict indique le statut estimé du billet. Le score de confiance va de 0.0 à 1.0: plus il est élevé, plus la prédiction est fiable.',
          ),
          _GuideSection(
            title: 'Limites du système',
            content:
                'Les billets endommagés, les photos floues ou un éclairage extrême peuvent réduire la fiabilité de la détection.',
          ),
        ],
      ),
    );
  }
}

class _GuideSection extends StatelessWidget {
  final String title;
  final String content;

  const _GuideSection({required this.title, required this.content});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            Text(content),
          ],
        ),
      ),
    );
  }
}
