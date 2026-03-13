// File: cfagard_mobile/lib/models/entree_historique.dart
import 'dart:convert';

class EntreeHistorique {
  final int? id;
  final String verdict;
  final double scoreConfiance;
  final String miniaturePath;
  final DateTime dateSauvegarde;
  final List<String> anomalies;

  const EntreeHistorique({
    this.id,
    required this.verdict,
    required this.scoreConfiance,
    required this.miniaturePath,
    required this.dateSauvegarde,
    required this.anomalies,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'verdict': verdict,
      'score_confiance': scoreConfiance,
      'miniature_path': miniaturePath,
      'date_sauvegarde': dateSauvegarde.toIso8601String(),
      'anomalies': jsonEncode(anomalies),
    };
  }

  factory EntreeHistorique.fromMap(Map<String, dynamic> map) {
    final raw = map['anomalies']?.toString() ?? '[]';
    final decoded = jsonDecode(raw);

    return EntreeHistorique(
      id: map['id'] as int?,
      verdict: map['verdict'].toString(),
      scoreConfiance: (map['score_confiance'] as num).toDouble(),
      miniaturePath: map['miniature_path'].toString(),
      dateSauvegarde: DateTime.parse(map['date_sauvegarde'].toString()),
      anomalies: (decoded as List<dynamic>).map((e) => e.toString()).toList(),
    );
  }
}
