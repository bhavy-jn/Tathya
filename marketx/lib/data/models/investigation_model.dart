class InvestigationRecord {
  final String id;
  final String query;
  final String category;
  final String date;
  final String status; // 'Verified', 'Completed', 'Engine Analyzing'
  final int findingsCount;
  final double claimGapScore; // 0.0 to 10.0 (higher = larger gap between claim & reality)
  final int ghostMatchesCount;
  final String demandOpportunityLevel; // 'High', 'Medium', 'Critical'
  final String summary;
  final List<String> keyFindings;
  final String topRecommendation;

  const InvestigationRecord({
    required this.id,
    required this.query,
    required this.category,
    required this.date,
    required this.status,
    required this.findingsCount,
    required this.claimGapScore,
    required this.ghostMatchesCount,
    required this.demandOpportunityLevel,
    required this.summary,
    required this.keyFindings,
    required this.topRecommendation,
  });
}

class StatMetric {
  final String label;
  final String value;
  final String changePercentage;
  final bool isPositive;
  final String subtitle;

  const StatMetric({
    required this.label,
    required this.value,
    required this.changePercentage,
    required this.isPositive,
    required this.subtitle,
  });
}

class EngineInsight {
  final String engineName;
  final String title;
  final String summary;
  final double confidenceScore;
  final Map<String, String> keyStats;

  const EngineInsight({
    required this.engineName,
    required this.title,
    required this.summary,
    required this.confidenceScore,
    required this.keyStats,
  });
}
