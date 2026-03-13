// File: cfagard_mobile/lib/models/analyse.dart
class ResultatAnalyse {
  final String verdict;
  final double scoreConfiance;
  final List<String> anomalies;
  final double tempsTraitement;

  const ResultatAnalyse({
    required this.verdict,
    required this.scoreConfiance,
    required this.anomalies,
    required this.tempsTraitement,
  });

  factory ResultatAnalyse.fromJson(Map<String, dynamic> json) {
    return ResultatAnalyse(
      verdict: (json['verdict'] ?? 'INDETERMINE').toString(),
      scoreConfiance: (json['score_confiance'] as num?)?.toDouble() ?? 0.0,
      anomalies: (json['anomalies'] as List<dynamic>? ?? const [])
          .map((e) => e.toString())
          .toList(),
      tempsTraitement: (json['temps_traitement'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'verdict': verdict,
      'score_confiance': scoreConfiance,
      'anomalies': anomalies,
      'temps_traitement': tempsTraitement,
    };
  }

  Map<String, dynamic> toMap() => toJson();

  factory ResultatAnalyse.fromMap(Map<String, dynamic> map) {
    return ResultatAnalyse.fromJson(map);
  }
}
