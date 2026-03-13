// File: cfagard_mobile/lib/ui/screens/result_screen.dart
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../main.dart';
import '../../models/analyse.dart';
import '../../models/entree_historique.dart';
import '../../services/local_service.dart';
import '../widgets/confidence_bar.dart';
import '../widgets/verdict_badge.dart';

class ResultScreenArgs {
  final ResultatAnalyse analyse;
  final String imagePath;

  ResultScreenArgs({required this.analyse, required this.imagePath});
}

class ResultScreen extends StatefulWidget {
  final ResultScreenArgs args;

  const ResultScreen({super.key, required this.args});

  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> {
  final LocalService _localService = LocalService();
  bool _saved = false;

  @override
  void initState() {
    super.initState();
    _saveHistory();
  }

  Future<void> _saveHistory() async {
    if (_saved) return;
    _saved = true;

    final a = widget.args.analyse;
    final entry = EntreeHistorique(
      verdict: a.verdict,
      scoreConfiance: a.scoreConfiance,
      miniaturePath: widget.args.imagePath,
      dateSauvegarde: DateTime.now(),
      anomalies: a.anomalies,
    );

    try {
      await _localService.sauvegarder(entry);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${tr(context, 'save_history_failed')}: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final analyse = widget.args.analyse;
    final file = File(widget.args.imagePath);

    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'result'))),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            VerdictBadge(verdict: analyse.verdict),
            const SizedBox(height: 16),
            Text(tr(context, 'confidence')),
            const SizedBox(height: 8),
            ConfidenceBar(score: analyse.scoreConfiance),
            const SizedBox(height: 16),
            if (analyse.anomalies.isNotEmpty) ...[
              Text(tr(context, 'anomalies'), style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 8),
              ...analyse.anomalies.map(
                (a) => ListTile(
                  dense: true,
                  leading: const Icon(Icons.warning_amber_rounded, color: Color(0xFFF57C00)),
                  title: Text(a),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Text('${tr(context, 'processing_time')}: ${analyse.tempsTraitement.toStringAsFixed(3)} s'),
            const SizedBox(height: 16),
            Container(
              height: 180,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.shade400),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: file.existsSync()
                    ? Image.file(file, fit: BoxFit.cover)
                    : Center(child: Text(tr(context, 'thumbnail_unavailable'))),
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => context.go('/'),
              child: Text(tr(context, 'new_analysis')),
            ),
            const SizedBox(height: 8),
            OutlinedButton(
              onPressed: () => context.go('/history'),
              child: Text(tr(context, 'view_history')),
            ),
          ],
        ),
      ),
    );
  }
}
