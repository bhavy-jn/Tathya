import 'product_model.dart';

enum WinnerStatus { recommended, original, equal }

class SpecComparison {
  final String featureName;
  final String originalValue;
  final String recommendedValue;
  final WinnerStatus winner;

  const SpecComparison({
    required this.featureName,
    required this.originalValue,
    required this.recommendedValue,
    required this.winner,
  });
}

class Recommendation {
  final Product originalProduct;
  final Product recommendedProduct;
  final String selectionReason;
  final List<String> keyAdvantages;
  final List<String> keyTradeOffs;
  final String priceAdvantage;
  final String customerFeedbackDelta;
  final List<SpecComparison> specComparisons;

  const Recommendation({
    required this.originalProduct,
    required this.recommendedProduct,
    required this.selectionReason,
    required this.keyAdvantages,
    required this.keyTradeOffs,
    required this.priceAdvantage,
    required this.customerFeedbackDelta,
    required this.specComparisons,
  });
}
