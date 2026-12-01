class DemandSignal {
  final String id;
  final String title;
  final String category;
  final String problemDescription;
  final String customerNeed;
  final String potentialSolution;
  final String opportunityLevel; // 'Critical', 'High', 'Medium'
  final int sourceCount;
  final List<String> exampleQuotes;
  final String? region;

  const DemandSignal({
    required this.id,
    required this.title,
    required this.category,
    required this.problemDescription,
    required this.customerNeed,
    required this.potentialSolution,
    required this.opportunityLevel,
    required this.sourceCount,
    required this.exampleQuotes,
    this.region,
  });
}

class DemandCluster {
  final String id;
  final String clusterName;
  final String explanation;
  final int sourceCount;
  final List<String> exampleRequests;
  final String category;

  const DemandCluster({
    required this.id,
    required this.clusterName,
    required this.explanation,
    required this.sourceCount,
    required this.exampleRequests,
    required this.category,
  });
}

class DemandGhostAnalysis {
  final String category;
  final String problemQuery;
  final String locationQuery;
  final String? filterSummary;
  final List<String> recurringProblems;
  final List<String> requestedFeatures;
  final List<String> unmetNeeds;
  final List<String> existingLimitations;
  final List<DemandSignal> opportunities;
  final List<DemandCluster> clusters;

  const DemandGhostAnalysis({
    required this.category,
    this.problemQuery = '',
    this.locationQuery = '',
    this.filterSummary,
    required this.recurringProblems,
    required this.requestedFeatures,
    required this.unmetNeeds,
    required this.existingLimitations,
    required this.opportunities,
    required this.clusters,
  });

  factory DemandGhostAnalysis.fromFastApiJson(Map<String, dynamic> response, String categoryQuery) {
    final data = (response['data'] as Map<String, dynamic>?) ?? response;
    final content = (data['content'] as Map<String, dynamic>?) ?? data;

    final topic = content['topic']?.toString() ?? categoryQuery;
    final location = content['location']?.toString() ?? '';

    final rawClusters = (content['clusters'] as List<dynamic>?) ?? [];
    final parsedClusters = <DemandCluster>[];
    final recurringProblems = <String>[];
    final requestedFeatures = <String>[];
    final unmetNeeds = <String>[];

    for (int i = 0; i < rawClusters.length; i++) {
      final c = rawClusters[i];
      if (c is Map<String, dynamic>) {
        final theme = c['theme']?.toString() ?? 'Customer Feedback Theme';
        final desc = c['description']?.toString() ?? 'Analyzed customer signal cluster.';
        final typeStr = c['category']?.toString().toLowerCase() ?? 'problem';
        final count = (c['demand_signal_count'] as num?)?.toInt() ?? (c['evidence_ids'] as List<dynamic>?)?.length ?? 1;

        if (typeStr == 'problem') {
          recurringProblems.add(theme);
        } else if (typeStr == 'feature_request') {
          requestedFeatures.add(theme);
        } else {
          unmetNeeds.add(theme);
        }

        parsedClusters.add(
          DemandCluster(
            id: 'cluster_api_$i',
            clusterName: theme,
            explanation: desc,
            sourceCount: count,
            exampleRequests: [desc],
            category: typeStr == 'feature_request' ? 'Feature Request' : (typeStr == 'unmet_need' ? 'Unmet Need' : 'Customer Problem'),
          ),
        );
      }
    }

    final rawOpps = (content['opportunities'] as List<dynamic>?) ?? [];
    final parsedOpps = <DemandSignal>[];

    for (int i = 0; i < rawOpps.length; i++) {
      final o = rawOpps[i];
      if (o is Map<String, dynamic>) {
        final title = o['title']?.toString() ?? 'Commercial Opportunity';
        final rationale = o['rationale']?.toString() ?? 'Derived from customer cluster analysis.';
        final target = o['target_segment']?.toString() ?? 'Target Segment';
        final linked = (o['linked_clusters'] as List<dynamic>?)?.map((e) => e.toString()).join(' • ') ?? 'Linked Cluster Solution';
        final conf = (o['confidence'] as Map<String, dynamic>?)?['score'] as num?;
        final confScore = conf?.toDouble() ?? 0.85;

        final evIds = (o['evidence_ids'] as List<dynamic>?)?.length ?? 1;

        parsedOpps.add(
          DemandSignal(
            id: 'opp_api_$i',
            title: title,
            category: topic,
            problemDescription: rationale,
            customerNeed: target,
            potentialSolution: linked,
            opportunityLevel: confScore > 0.88 ? 'Critical' : 'High',
            sourceCount: evIds,
            exampleQuotes: [rationale],
            region: location.isNotEmpty ? location : null,
          ),
        );
      }
    }

    // Google Trends facts if available
    final facts = (content['verified_facts'] as List<dynamic>?) ?? [];
    String? trendFact;
    if (facts.isNotEmpty && facts[0] is Map<String, dynamic>) {
      trendFact = (facts[0] as Map<String, dynamic>)['fact']?.toString();
    }

    return DemandGhostAnalysis(
      category: topic,
      problemQuery: '',
      locationQuery: location,
      filterSummary: trendFact,
      recurringProblems: recurringProblems.isNotEmpty ? recurringProblems : ['Customer feedback signal analysis in progress'],
      requestedFeatures: requestedFeatures.isNotEmpty ? requestedFeatures : ['Feature requests extracted from review corpus'],
      unmetNeeds: unmetNeeds.isNotEmpty ? unmetNeeds : ['Unmet customer needs identified'],
      existingLimitations: const ['Signals inferred from public discussion snippets and search trends'],
      opportunities: parsedOpps,
      clusters: parsedClusters,
    );
  }
}
