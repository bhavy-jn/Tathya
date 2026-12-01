class Product {
  final String id;
  final String name;
  final String brand;
  final String price;
  final String category;
  final String imageUrl;
  final Map<String, String> specs;
  final double rating;
  final int reviewCount;
  final String shortDescription;
  final String modelNumber;

  const Product({
    required this.id,
    required this.name,
    required this.brand,
    required this.price,
    required this.category,
    required this.imageUrl,
    required this.specs,
    required this.rating,
    required this.reviewCount,
    required this.shortDescription,
    required this.modelNumber,
  });

  factory Product.fromQuery(String rawQuery) {
    final query = rawQuery.trim();
    if (query.isEmpty) {
      return const Product(
        id: 'prod_default',
        name: 'Target Product',
        brand: 'Target Brand',
        price: 'Market Listing',
        category: 'Consumer Intelligence',
        imageUrl: 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400',
        specs: {'Status': 'Active Audit'},
        rating: 4.5,
        reviewCount: 1250,
        shortDescription: 'Product intelligence target.',
        modelNumber: 'MX-2026-AUDIT',
      );
    }

    final lower = query.toLowerCase();

    // Infer Brand
    String inferredBrand = 'Target Brand';
    if (lower.contains('samsung')) {
      inferredBrand = 'Samsung';
    } else if (lower.contains('apple') || lower.contains('iphone') || lower.contains('macbook') || lower.contains('ipad')) {
      inferredBrand = 'Apple';
    } else if (lower.contains('boat')) {
      inferredBrand = 'boAt';
    } else if (lower.contains('sony')) {
      inferredBrand = 'Sony';
    } else if (lower.contains('bose')) {
      inferredBrand = 'Bose';
    } else if (lower.contains('jbl')) {
      inferredBrand = 'JBL';
    } else if (lower.contains('dell')) {
      inferredBrand = 'Dell';
    } else if (lower.contains('hp')) {
      inferredBrand = 'HP';
    } else if (lower.contains('lenovo')) {
      inferredBrand = 'Lenovo';
    } else if (lower.contains('asus')) {
      inferredBrand = 'Asus';
    } else {
      final words = query.split(' ');
      if (words.isNotEmpty && words.first.length >= 2) {
        inferredBrand = words.first[0].toUpperCase() + words.first.substring(1);
      }
    }

    // Infer Category
    String inferredCategory = 'General Market Intelligence';
    if (lower.contains('phone') || lower.contains('galaxy') || lower.contains('iphone') || lower.contains('mobile') || lower.contains('5g')) {
      inferredCategory = 'Smartphones & Mobile Tech';
    } else if (lower.contains('laptop') || lower.contains('computer') || lower.contains('macbook') || lower.contains('desktop')) {
      inferredCategory = 'Computers & Hardware';
    } else if (lower.contains('earbud') || lower.contains('airdopes') || lower.contains('airpods') || lower.contains('tws') || lower.contains('headphone') || lower.contains('audio') || lower.contains('speaker') || lower.contains('boat')) {
      inferredCategory = 'Consumer Audio & Accessories';
    } else if (lower.contains('watch') || lower.contains('band') || lower.contains('wearable') || lower.contains('fitness')) {
      inferredCategory = 'Wearable Tech & Smartwatches';
    }

    final sanitizedId = 'prod_${query.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_')}';

    return Product(
      id: sanitizedId,
      name: query,
      brand: inferredBrand,
      price: 'Market Listing',
      category: inferredCategory,
      imageUrl: 'https://images.unsplash.com/photo-1590658268037-6bf12165a8df?w=400',
      specs: {
        'Search Target': query,
        'Brand': inferredBrand,
        'Category': inferredCategory,
      },
      rating: 4.4,
      reviewCount: 2480,
      shortDescription: 'Product intelligence target: $query.',
      modelNumber: 'MX-${sanitizedId.hashCode.abs().toString().padLeft(4, '0').substring(0, 4)}',
    );
  }
}
