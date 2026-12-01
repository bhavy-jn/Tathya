import 'dart:developer' as dev;
import '../models/product_model.dart';
import '../models/claim_gap_model.dart';
import '../models/ghost_market_model.dart';
import '../models/demand_ghost_model.dart';
import '../models/recommendation_model.dart';
import '../mock/mock_products.dart';
import '../mock/mock_intelligence.dart';
import '../services/api_service.dart';

class IntelligenceRepository {
  final ApiService? _apiService;
  String lastDataSource = 'demo_offline';
  final Map<String, Product> _dynamicProducts = {};

  IntelligenceRepository({ApiService? apiService}) : _apiService = apiService;

  void registerProduct(Product product) {
    _dynamicProducts[product.id] = product;
  }

  List<Product> getSampleProducts() {
    return MockProducts.sampleCatalog;
  }

  Product getProductById(String id) {
    if (_dynamicProducts.containsKey(id)) {
      return _dynamicProducts[id]!;
    }
    return MockProducts.sampleCatalog.firstWhere(
      (p) => p.id == id,
      orElse: () => Product.fromQuery(id),
    );
  }

  List<Product> searchProducts(String query) {
    if (query.trim().isEmpty) return MockProducts.sampleCatalog;
    final normalized = query.toLowerCase();
    return MockProducts.sampleCatalog.where((p) {
      return p.name.toLowerCase().contains(normalized) ||
          p.brand.toLowerCase().contains(normalized) ||
          p.category.toLowerCase().contains(normalized);
    }).toList();
  }

  Future<ClaimGapAnalysis> getClaimGapAnalysis(String productId) async {
    final product = getProductById(productId);
    final apiService = _apiService;

    if (apiService != null) {
      try {
        final response = await apiService.analyzeTransparency(
          product: product.name,
          brand: product.brand,
        );
        lastDataSource = 'live_fastapi';
        return ClaimGapAnalysis.fromFastApiJson(response, productId);
      } catch (e, st) {
        lastDataSource = 'demo_offline';
        dev.log('FastAPI ClaimGap request failed, falling back to mock dataset: $e', error: e, stackTrace: st);
      }
    }

    lastDataSource = 'demo_offline';
    await Future.delayed(const Duration(milliseconds: 300));
    return MockIntelligence.getClaimGapForProduct(product);
  }

  Future<GhostMarketAnalysis> getGhostMarketAnalysis(String productId) async {
    final product = getProductById(productId);
    final apiService = _apiService;

    if (apiService != null) {
      try {
        final response = await apiService.compareProducts(
          productA: product.name,
        );
        lastDataSource = 'live_fastapi';
        return GhostMarketAnalysis.fromFastApiJson(response, productId);
      } catch (e, st) {
        lastDataSource = 'demo_offline';
        dev.log('FastAPI GhostMarket request failed, falling back to mock dataset: $e', error: e, stackTrace: st);
      }
    }

    lastDataSource = 'demo_offline';
    await Future.delayed(const Duration(milliseconds: 300));
    return MockIntelligence.getGhostMarketForProduct(product);
  }

  Future<DemandGhostAnalysis> getDemandGhostAnalysis(
    String category, {
    String problem = '',
    String location = '',
  }) async {
    final apiService = _apiService;

    if (apiService != null) {
      try {
        final response = await apiService.analyzeDemand(
          topic: category,
          location: location,
        );
        lastDataSource = 'live_fastapi';
        return DemandGhostAnalysis.fromFastApiJson(response, category);
      } catch (e, st) {
        lastDataSource = 'demo_offline';
        dev.log('FastAPI DemandGhost request failed, falling back to mock dataset: $e', error: e, stackTrace: st);
      }
    }

    lastDataSource = 'demo_offline';

    await Future.delayed(const Duration(milliseconds: 300));
    return MockIntelligence.getDemandGhostForQuery(
      category: category,
      problem: problem,
      location: location,
    );
  }

  Future<Recommendation> getRecommendation(String productId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final product = getProductById(productId);
    return MockIntelligence.getRecommendationForProduct(product);
  }
}
