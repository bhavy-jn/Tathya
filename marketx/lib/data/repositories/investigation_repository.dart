import '../models/investigation_model.dart';
import '../mock/mock_data.dart';

class InvestigationRepository {
  List<InvestigationRecord> getRecentInvestigations() {
    return MockData.recentInvestigations;
  }

  List<StatMetric> getOverviewStats() {
    return MockData.overviewStats;
  }

  Future<InvestigationRecord> searchAndInvestigate(String query) async {
    // Simulate real backend processing delay for demo/Phase 1
    await Future.delayed(const Duration(milliseconds: 1400));

    final normalized = query.trim().toLowerCase();

    // Check if matching mock record exists
    final matched = MockData.recentInvestigations.firstWhere(
      (r) => r.query.toLowerCase().contains(normalized) || normalized.contains(r.query.toLowerCase()),
      orElse: () => InvestigationRecord(
        id: 'inv_new_${DateTime.now().millisecondsSinceEpoch}',
        query: query.isEmpty ? 'Custom Product Search' : query,
        category: 'General Market Intelligence',
        date: 'Just Now',
        status: 'Verified',
        findingsCount: 37,
        claimGapScore: 6.8,
        ghostMatchesCount: 14,
        demandOpportunityLevel: 'High',
        summary:
            'Tathya Intelligence Engines completed real-time signal aggregation. Key claim discrepancies and manufacturer relationships identified.',
        keyFindings: [
          'ClaimGap: Marketing claims show a 32% deviation from customer performance logs in daily durability.',
          'GhostMarket: 4 competitor products identified sharing identical motherboard/chassis designs.',
          'DemandGhost: High demand gap identified for improved battery endurance and transparent pricing.',
        ],
        topRecommendation:
          'Tathya Engine recommends evaluated Model Alpha-2 for maximum value-to-claim integrity.',
      ),
    );

    return matched;
  }
}
