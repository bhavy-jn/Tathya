import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/models/claim_gap_model.dart';
import '../data/models/demand_ghost_model.dart';
import '../data/models/ghost_market_model.dart';
import '../data/models/investigation_model.dart';
import '../data/models/product_model.dart';
import '../data/models/recommendation_model.dart';
import '../data/mock/mock_products.dart';
import '../data/repositories/investigation_repository.dart';
import '../data/repositories/intelligence_repository.dart';
import '../data/services/api_service.dart';

class DemandQuery {
  final String category;
  final String problem;
  final String location;

  const DemandQuery({
    required this.category,
    required this.problem,
    required this.location,
  });

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is DemandQuery &&
          runtimeType == other.runtimeType &&
          category == other.category &&
          problem == other.problem &&
          location == other.location;

  @override
  int get hashCode => Object.hash(category, problem, location);
}

// Services & Repositories
final apiServiceProvider = Provider<ApiService>((ref) {
  return ApiService();
});

final investigationRepositoryProvider = Provider<InvestigationRepository>((ref) {
  return InvestigationRepository();
});

final intelligenceRepositoryProvider = Provider<IntelligenceRepository>((ref) {
  final apiService = ref.watch(apiServiceProvider);
  return IntelligenceRepository(apiService: apiService);
});

// Sidebar Collapsed State Provider
final sidebarCollapsedProvider = StateProvider<bool>((ref) => false);

// Active Search Query Provider
final searchQueryProvider = StateProvider<String>((ref) => '');

// Currently Selected Product for Investigation & Engine Analysis
final selectedProductProvider = StateProvider<Product>((ref) {
  return MockProducts.sampleCatalog.first;
});

// Investigation Progress & Status State
final investigationProgressProvider = StateProvider<double>((ref) => 1.0);
final investigationStatusProvider = StateProvider<String>((ref) => 'completed');

// Demand Discovery Search State
final demandCategoryQueryProvider =
    StateProvider<String>((ref) => 'Consumer Audio & Earbuds');
final demandProblemQueryProvider =
    StateProvider<String>((ref) => 'Wind noise & battery duration');
final demandLocationQueryProvider =
    StateProvider<String>((ref) => '');

// Engine & Recommendation Async Data Providers (cached per parameter)
final claimGapAnalysisProvider =
    FutureProvider.family<ClaimGapAnalysis, String>((ref, productId) async {
  final repo = ref.watch(intelligenceRepositoryProvider);
  return repo.getClaimGapAnalysis(productId);
});

final ghostMarketAnalysisProvider =
    FutureProvider.family<GhostMarketAnalysis, String>((ref, productId) async {
  final repo = ref.watch(intelligenceRepositoryProvider);
  return repo.getGhostMarketAnalysis(productId);
});

final demandGhostAnalysisProvider =
    FutureProvider.family<DemandGhostAnalysis, DemandQuery>((ref, query) async {
  final repo = ref.watch(intelligenceRepositoryProvider);
  return repo.getDemandGhostAnalysis(
    query.category,
    problem: query.problem,
    location: query.location,
  );
});

final recommendationProvider =
    FutureProvider.family<Recommendation, String>((ref, productId) async {
  final repo = ref.watch(intelligenceRepositoryProvider);
  return repo.getRecommendation(productId);
});

// Recent Investigations List Provider
final recentInvestigationsProvider =
    StateNotifierProvider<RecentInvestigationsNotifier, List<InvestigationRecord>>((ref) {
  final repo = ref.watch(investigationRepositoryProvider);
  return RecentInvestigationsNotifier(repo.getRecentInvestigations());
});

class RecentInvestigationsNotifier extends StateNotifier<List<InvestigationRecord>> {
  RecentInvestigationsNotifier(super.initialState);

  void addInvestigation(InvestigationRecord record) {
    state = [record, ...state];
  }
}

// Selected Investigation for Detail Modal Provider
final selectedInvestigationProvider = StateProvider<InvestigationRecord?>((ref) => null);

// Search Loading State Provider
final isSearchingProvider = StateProvider<bool>((ref) => false);

// Unread Notifications Count Provider
final unreadNotificationsCountProvider = StateProvider<int>((ref) => 3);

// Unified Investigation Trigger Helper
Product startUnifiedInvestigation(dynamic ref, String rawQuery, {Product? productOverride}) {
  final query = rawQuery.trim();

  // Resolve Product
  Product targetProduct;
  if (productOverride != null) {
    targetProduct = productOverride;
  } else {
    final catalog = ref.read(intelligenceRepositoryProvider).getSampleProducts();
    final match = catalog.firstWhere(
      (p) => p.name.toLowerCase() == query.toLowerCase() || p.id == query,
      orElse: () => Product.fromQuery(query),
    );
    targetProduct = match;
  }

  // Register Product with Repository
  ref.read(intelligenceRepositoryProvider).registerProduct(targetProduct);

  // Update Global Selected Product
  ref.read(selectedProductProvider.notifier).state = targetProduct;

  // Synchronize DemandGhost State
  ref.read(demandCategoryQueryProvider.notifier).state = targetProduct.category;
  ref.read(demandProblemQueryProvider.notifier).state = targetProduct.name;

  // Refresh Engine Cache for Active Product
  ref.invalidate(claimGapAnalysisProvider(targetProduct.id));
  ref.invalidate(ghostMarketAnalysisProvider(targetProduct.id));
  ref.invalidate(recommendationProvider(targetProduct.id));
  ref.invalidate(demandGhostAnalysisProvider);

  // Append Record to History
  final record = InvestigationRecord(
    id: 'inv_${targetProduct.id}_${DateTime.now().millisecondsSinceEpoch}',
    query: targetProduct.name,
    category: targetProduct.category,
    date: 'Just Now',
    status: 'Verified',
    findingsCount: 42,
    claimGapScore: 4.8,
    ghostMatchesCount: 15,
    demandOpportunityLevel: 'High',
    summary: 'Tathya Intelligence Engines completed multi-source audit for ${targetProduct.name}.',
    keyFindings: [
      'ClaimGap: Audited marketing claims against user feedback logs for ${targetProduct.name}.',
      'GhostMarket: Mapped hardware component specifications & candidate relationships.',
      'DemandGhost: Clustered customer problem signals and unserved market gaps in ${targetProduct.category}.',
    ],
    topRecommendation: 'Evaluated alternative recommendations for ${targetProduct.name}.',
  );

  ref.read(recentInvestigationsProvider.notifier).addInvestigation(record);
  return targetProduct;
}

void restoreInvestigationRecord(dynamic ref, InvestigationRecord record) {
  final catalog = ref.read(intelligenceRepositoryProvider).getSampleProducts();
  final targetProduct = catalog.firstWhere(
    (p) => p.name.toLowerCase() == record.query.toLowerCase() || p.category == record.category,
    orElse: () => Product.fromQuery(record.query),
  );

  ref.read(intelligenceRepositoryProvider).registerProduct(targetProduct);
  ref.read(selectedProductProvider.notifier).state = targetProduct;
  ref.read(demandCategoryQueryProvider.notifier).state = targetProduct.category;
  ref.read(demandProblemQueryProvider.notifier).state = record.query;

  ref.invalidate(claimGapAnalysisProvider(targetProduct.id));
  ref.invalidate(ghostMarketAnalysisProvider(targetProduct.id));
  ref.invalidate(recommendationProvider(targetProduct.id));
  ref.invalidate(demandGhostAnalysisProvider);
}
