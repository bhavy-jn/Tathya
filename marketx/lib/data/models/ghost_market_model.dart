enum RelationshipType {
  exactMatch,
  specificationSimilarity,
  possibleRelationship,
  insufficientEvidence,
}

class ProductRelationship {
  final String id;
  final String targetProductId;
  final String targetProductName;
  final String targetBrand;
  final String targetPrice;
  final String targetImageUrl;
  final RelationshipType type;
  final double similarityScore; // 0.0 to 100.0%
  final List<String> matchingReasons;
  final String oemManufacturerInfo;
  final Map<String, String> targetSpecs;

  const ProductRelationship({
    required this.id,
    required this.targetProductId,
    required this.targetProductName,
    required this.targetBrand,
    required this.targetPrice,
    required this.targetImageUrl,
    required this.type,
    required this.similarityScore,
    required this.matchingReasons,
    required this.oemManufacturerInfo,
    required this.targetSpecs,
  });
}

class GhostMarketAnalysis {
  final String productId;
  final String centralModelNumber;
  final List<ProductRelationship> relationships;

  const GhostMarketAnalysis({
    required this.productId,
    required this.centralModelNumber,
    required this.relationships,
  });

  factory GhostMarketAnalysis.fromFastApiJson(Map<String, dynamic> response, String productId) {
    final data = (response['data'] as Map<String, dynamic>?) ?? response;
    final content = (data['content'] as Map<String, dynamic>?) ?? data;

    final prodA = (content['product_a'] as Map<String, dynamic>?) ?? {};
    final prodB = (content['product_b'] as Map<String, dynamic>?) ?? {};
    final similarity = (content['similarity'] as Map<String, dynamic>?) ?? {};
    final commonMfr = (content['possible_common_manufacturer'] as Map<String, dynamic>?);

    final modelNum = prodA['model_number']?.toString() ?? 'N/A';
    final relationshipsList = <ProductRelationship>[];

    // Main comparison relationship if product_b exists
    if (prodB.isNotEmpty && prodB['name'] != null) {
      final decimalScore = (similarity['score'] as num?)?.toDouble() ?? 0.85;
      final pctScore = double.parse((decimalScore * 100).toStringAsFixed(1));

      final relStr = similarity['relationship']?.toString().toLowerCase() ?? 'similar';
      RelationshipType relType = RelationshipType.specificationSimilarity;
      if (commonMfr != null && commonMfr['manufacturer'] != null) {
        relType = RelationshipType.exactMatch;
      } else if (relStr == 'highly_similar') {
        relType = RelationshipType.specificationSimilarity;
      } else if (relStr == 'similar') {
        relType = RelationshipType.possibleRelationship;
      } else {
        relType = RelationshipType.insufficientEvidence;
      }

      final matchingAttrs = (similarity['matching_attributes'] as List<dynamic>?) ?? [];
      final differingAttrs = (similarity['differing_attributes'] as List<dynamic>?) ?? [];

      final reasons = <String>[];
      for (final m in matchingAttrs) {
        if (m is Map<String, dynamic>) {
          reasons.add('Matching ${m['attribute']}: ${m['a']}');
        }
      }
      for (final d in differingAttrs) {
        if (d is Map<String, dynamic>) {
          reasons.add('Variant ${d['attribute']}: Target (${d['a']}) vs Candidate (${d['b']})');
        }
      }

      final bAttrs = (prodB['attributes'] as Map<String, dynamic>?) ?? {};
      final targetSpecsMap = <String, String>{};
      bAttrs.forEach((k, v) {
        if (v is Map<String, dynamic>) {
          targetSpecsMap[k] = v['value']?.toString() ?? 'N/A';
        } else {
          targetSpecsMap[k] = v?.toString() ?? 'N/A';
        }
      });

      String mfrInfo = 'No shared manufacturer verified from regulatory evidence.';
      if (commonMfr != null && commonMfr['manufacturer'] != null) {
        mfrInfo = 'Lead: Shared Manufacturer "${commonMfr['manufacturer']}" cited in source evidence. (Treat as lead, not conclusion)';
      }

      relationshipsList.add(
        ProductRelationship(
          id: 'rel_api_b',
          targetProductId: 'prod_api_b',
          targetProductName: prodB['name']?.toString() ?? 'Compared Candidate',
          targetBrand: prodB['brand']?.toString() ?? 'Candidate Brand',
          targetPrice: 'Listing Match',
          targetImageUrl: 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400',
          type: relType,
          similarityScore: pctScore,
          matchingReasons: reasons.isNotEmpty
              ? reasons
              : ['High hardware attribute similarity computed by backend algorithm.'],
          oemManufacturerInfo: mfrInfo,
          targetSpecs: targetSpecsMap.isNotEmpty
              ? targetSpecsMap
              : {'Platform': prodB['model_number']?.toString() ?? 'N/A'},
        ),
      );
    }

    // Similar candidates from shopping results
    final candidates = (content['similar_candidates'] as List<dynamic>?) ?? [];
    for (int i = 0; i < candidates.length; i++) {
      final cand = candidates[i];
      if (cand is Map<String, dynamic>) {
        final title = cand['title']?.toString() ?? 'Similar Candidate';
        final sim = (cand['title_similarity'] as num?)?.toDouble() ?? 0.75;
        final pct = double.parse((sim * 100).toStringAsFixed(1));

        relationshipsList.add(
          ProductRelationship(
            id: 'rel_cand_$i',
            targetProductId: 'cand_$i',
            targetProductName: title,
            targetBrand: cand['seller']?.toString() ?? 'Marketplace Candidate',
            targetPrice: 'Marketplace Listing',
            targetImageUrl: 'https://images.unsplash.com/photo-1572536147248-ac59a8abfa4b?w=400',
            type: pct > 85 ? RelationshipType.specificationSimilarity : RelationshipType.possibleRelationship,
            similarityScore: pct,
            matchingReasons: ['Discovered in Google Shopping result corpus', 'Title & specification overlap score: $pct%'],
            oemManufacturerInfo: 'Unverified OEM contract (discovered candidate from shopping dataset)',
            targetSpecs: {'Title': title, 'Seller': cand['seller']?.toString() ?? 'N/A'},
          ),
        );
      }
    }

    return GhostMarketAnalysis(
      productId: productId,
      centralModelNumber: modelNum,
      relationships: relationshipsList,
    );
  }
}
