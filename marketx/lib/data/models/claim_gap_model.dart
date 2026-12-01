enum ClaimEvaluationStatus {
  supported,
  contradicted,
  mixed,
  inconclusive,
  insufficientEvidence,
}

class EvidenceSource {
  final String id;
  final String sourceName;
  final String date;
  final String excerpt;
  final String url;
  final String sentiment; // 'positive', 'negative', 'mixed'
  final bool isVerifiedFact; // Distinguish customer opinion vs lab/benchmarked fact

  const EvidenceSource({
    required this.id,
    required this.sourceName,
    required this.date,
    required this.excerpt,
    required this.url,
    required this.sentiment,
    this.isVerifiedFact = false,
  });
}

class ClaimFinding {
  final String id;
  final String originalClaim;
  final String category;
  final ClaimEvaluationStatus status;
  final int supportingCount;
  final int contradictingCount;
  final String explanation;
  final List<EvidenceSource> evidenceSources;

  const ClaimFinding({
    required this.id,
    required this.originalClaim,
    required this.category,
    required this.status,
    required this.supportingCount,
    required this.contradictingCount,
    required this.explanation,
    required this.evidenceSources,
  });
}

class ClaimGapAnalysis {
  final String productId;
  final double overallScore; // 0.0 to 10.0 (higher = larger gap between claim and reality)
  final double positivePercentage;
  final double negativePercentage;
  final double mixedPercentage;
  final List<String> commonComplaints;
  final List<String> appreciatedFeatures;
  final List<ClaimFinding> claims;

  const ClaimGapAnalysis({
    required this.productId,
    required this.overallScore,
    required this.positivePercentage,
    required this.negativePercentage,
    required this.mixedPercentage,
    required this.commonComplaints,
    required this.appreciatedFeatures,
    required this.claims,
  });

  int get supportedCount =>
      claims.where((c) => c.status == ClaimEvaluationStatus.supported).length;
  int get contradictedCount =>
      claims.where((c) => c.status == ClaimEvaluationStatus.contradicted).length;
  int get mixedCount =>
      claims.where((c) => c.status == ClaimEvaluationStatus.mixed).length;
  int get inconclusiveCount => claims
      .where((c) => c.status == ClaimEvaluationStatus.inconclusive)
      .length;
  int get insufficientCount => claims
      .where((c) => c.status == ClaimEvaluationStatus.insufficientEvidence)
      .length;

  factory ClaimGapAnalysis.fromFastApiJson(Map<String, dynamic> response, String productId) {
    final data = (response['data'] as Map<String, dynamic>?) ?? response;
    final content = (data['content'] as Map<String, dynamic>?) ?? data;

    // Evidence lookup map
    final rawEvidenceList = (data['evidence'] as List<dynamic>?) ?? [];
    final evidenceMap = <String, EvidenceSource>{};

    for (final raw in rawEvidenceList) {
      if (raw is Map<String, dynamic>) {
        final id = raw['id']?.toString() ?? '';
        final kind = raw['kind']?.toString().toLowerCase() ?? '';
        final isVerified = kind == 'official' || kind == 'spec';
        evidenceMap[id] = EvidenceSource(
          id: id,
          sourceName: raw['publisher']?.toString() ?? 'Web Evidence',
          date: raw['fetched_at'] != null ? 'Recent' : 'Verified Log',
          excerpt: raw['text']?.toString() ?? raw['title']?.toString() ?? '',
          url: raw['source_url']?.toString() ?? '',
          sentiment: raw['tag'] == 'official' ? 'positive' : 'mixed',
          isVerifiedFact: isVerified,
        );
      }
    }

    // Customer opinions & sentiment
    final opinions = content['customer_opinions'] as Map<String, dynamic>?;
    final sentiment = opinions?['overall_sentiment']?.toString().toLowerCase() ?? 'mixed';

    double posPct = 50.0;
    double negPct = 30.0;
    double mixPct = 20.0;

    if (sentiment == 'positive') {
      posPct = 72.0;
      negPct = 16.0;
      mixPct = 12.0;
    } else if (sentiment == 'negative') {
      posPct = 22.0;
      negPct = 64.0;
      mixPct = 14.0;
    } else if (sentiment == 'mixed') {
      posPct = 42.0;
      negPct = 38.0;
      mixPct = 20.0;
    }

    final posThemes = (opinions?['positive_themes'] as List<dynamic>?) ?? [];
    final appreciated = posThemes
        .map((t) => t is Map<String, dynamic> ? t['theme']?.toString() : null)
        .whereType<String>()
        .toList();

    final complaintThemes = (opinions?['complaint_themes'] as List<dynamic>?) ?? [];
    final complaints = complaintThemes
        .map((t) => t is Map<String, dynamic> ? t['theme']?.toString() : null)
        .whereType<String>()
        .toList();

    // Claims
    final rawClaims = (content['claim_analysis'] as List<dynamic>?) ?? [];
    final parsedClaims = <ClaimFinding>[];

    int supN = 0;
    int conN = 0;
    int mixN = 0;
    int incN = 0;

    for (int i = 0; i < rawClaims.length; i++) {
      final rawC = rawClaims[i];
      if (rawC is Map<String, dynamic>) {
        final verdictStr = rawC['verdict']?.toString().toLowerCase() ?? 'inconclusive';
        ClaimEvaluationStatus status;
        if (verdictStr == 'supported') {
          status = ClaimEvaluationStatus.supported;
          supN++;
        } else if (verdictStr == 'contradicted') {
          status = ClaimEvaluationStatus.contradicted;
          conN++;
        } else if (verdictStr == 'mixed') {
          status = ClaimEvaluationStatus.mixed;
          mixN++;
        } else if (verdictStr == 'inconclusive') {
          status = ClaimEvaluationStatus.inconclusive;
          incN++;
        } else {
          status = ClaimEvaluationStatus.insufficientEvidence;
        }

        final supIds = (rawC['supporting_evidence_ids'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [];
        final conIds = (rawC['contradicting_evidence_ids'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [];
        final srcIds = (rawC['claim_source_ids'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            [];

        final allCited = {...srcIds, ...supIds, ...conIds};
        final citedSources = allCited
            .map((id) => evidenceMap[id])
            .whereType<EvidenceSource>()
            .toList();

        parsedClaims.add(
          ClaimFinding(
            id: 'claim_api_$i',
            originalClaim: rawC['claim']?.toString() ?? 'Extracted Product Claim',
            category: 'Feature Analysis',
            status: status,
            supportingCount: supIds.length,
            contradictingCount: conIds.length,
            explanation: rawC['reasoning']?.toString() ?? 'Evaluated against multi-source evidence.',
            evidenceSources: citedSources,
          ),
        );
      }
    }

    // Defensible Claim Gap Score calculation:
    // Weighted formula: (10.0 * contradicted + 5.0 * (mixed + inconclusive)) / totalClaims
    // Scale 0.0 to 10.0. If no claims present, fallback to (100 - positivePercentage) / 10.0.
    double score = 5.0;
    if (parsedClaims.isNotEmpty) {
      score = ((conN * 10.0) + ((mixN + incN) * 5.0) + (supN * 0.0)) / parsedClaims.length;
      score = double.parse(score.clamp(0.0, 10.0).toStringAsFixed(1));
    } else {
      score = double.parse(((100.0 - posPct) / 10.0).clamp(0.0, 10.0).toStringAsFixed(1));
    }

    return ClaimGapAnalysis(
      productId: productId,
      overallScore: score,
      positivePercentage: posPct,
      negativePercentage: negPct,
      mixedPercentage: mixPct,
      commonComplaints: complaints.isNotEmpty ? complaints : ['No major complaints logged'],
      appreciatedFeatures: appreciated.isNotEmpty ? appreciated : ['Positive sentiment logged'],
      claims: parsedClaims,
    );
  }
}
