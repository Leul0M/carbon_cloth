class Product {
  final String id;
  final String title;
  final String category; // Men's Clothing, Women's Clothing, Jewelery, Electronics
  final double price;
  final double rating;
  final int reviewsCount;
  final String imageUrl;
  final String carbonImpact;
  final String carbonImpactBadge;
  final String description;
  final List<String> tags;
  final List<String> detailImages;
  final bool isCarbonNeutral;

  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.price,
    required this.rating,
    required this.reviewsCount,
    required this.imageUrl,
    required this.carbonImpact,
    required this.carbonImpactBadge,
    required this.description,
    required this.tags,
    required this.detailImages,
    this.isCarbonNeutral = true,
  });

  /// Creates a [Product] from a FakeStore API JSON object.
  factory Product.fromJson(Map<String, dynamic> json) {
    final rating = (json['rating'] as Map<String, dynamic>?) ?? {};
    final double rateValue = (rating['rate'] as num?)?.toDouble() ?? 0.0;
    final int countValue = (rating['count'] as num?)?.toInt() ?? 0;
    final String rawCategory = (json['category'] as String?) ?? '';
    final String imageUrl = (json['image'] as String?) ?? '';

    // Derive a clean display category label from FakeStore categories
    final String displayCategory = _mapCategory(rawCategory);

    // Derive eco badge based on rating – fun heuristic for the UI
    final String badge = rateValue >= 4.5
        ? 'A+'
        : rateValue >= 4.0
            ? 'A'
            : rateValue >= 3.0
                ? 'B'
                : 'C';

    return Product(
      id: json['id'].toString(),
      title: (json['title'] as String?) ?? 'Untitled',
      category: displayCategory,
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      rating: rateValue,
      reviewsCount: countValue,
      imageUrl: imageUrl,
      carbonImpact: 'Saving ${(rateValue * 0.4).toStringAsFixed(1)}kg CO2 vs. Standard Item',
      carbonImpactBadge: badge,
      description: (json['description'] as String?) ?? '',
      tags: _tagsForCategory(rawCategory),
      detailImages: [imageUrl],
      isCarbonNeutral: rateValue >= 3.5,
    );
  }

  static String _mapCategory(String raw) {
    switch (raw.toLowerCase()) {
      case "men's clothing":
        return "MEN";
      case "women's clothing":
        return "WOMEN";
      case 'jewelery':
        return 'JEWELLERY';
      case 'electronics':
        return 'ELECTRONICS';
      default:
        return raw.toUpperCase();
    }
  }

  static List<String> _tagsForCategory(String raw) {
    switch (raw.toLowerCase()) {
      case "men's clothing":
        return ['Cotton Blend', 'Durable', 'Casual Wear'];
      case "women's clothing":
        return ['Sustainable Fabric', 'Comfortable', 'Fashion Forward'];
      case 'jewelery':
        return ['Handcrafted', 'Ethically Sourced', 'Premium Quality'];
      case 'electronics':
        return ['Energy Efficient', 'Durable Build', 'Tech Forward'];
      default:
        return ['Quality Product'];
    }
  }
}

// Legacy mock products kept for reference / offline fallback
final List<Product> mockProducts = [
  Product(
    id: 'hemp-hoodie',
    title: 'Hemp Fiber Hoodie',
    category: 'MEN',
    price: 89.00,
    rating: 4.8,
    reviewsCount: 92,
    imageUrl: 'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600',
    carbonImpact: 'Saving 1.8kg CO2 vs. Standard Hoodie',
    carbonImpactBadge: 'A',
    description:
        'A premium, sustainably sourced hoodie made from organic hemp and cotton fibers. Breathable, durable, and naturally soft, it features a minimalist streetwear silhouette designed for everyday comfort and style.',
    tags: ['Hemp Blend', 'Organic Cotton', 'Low Water Impact'],
    detailImages: [
      'https://images.unsplash.com/photo-1556821840-3a63f95609a7?w=600',
      'https://images.unsplash.com/photo-1543163521-1bf539c55dd2?w=600',
    ],
    isCarbonNeutral: true,
  ),
  Product(
    id: 'linen-dress',
    title: 'Linen Summer Dress',
    category: 'WOMEN',
    price: 120.00,
    rating: 4.9,
    reviewsCount: 104,
    imageUrl:
        'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600',
    carbonImpact: 'Saving 3.1kg CO2 vs. Synthetic Dress',
    carbonImpactBadge: 'A+',
    description:
        'Crafted from pure European flax, this breathable linen dress features a relaxed, elegant drape. Dyed using non-toxic, eco-friendly plant pigments, it\'s perfect for warm weather and circular fashion advocates.',
    tags: ['100% Linen', 'Plant Dyed', 'Biodegradable'],
    detailImages: [
      'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600',
      'https://images.unsplash.com/photo-1572804013309-59a88b7e92f1?w=600',
    ],
    isCarbonNeutral: true,
  ),
  Product(
    id: 'denim-jacket',
    title: 'Eco-Denim Jacket',
    category: 'OUTERWEAR',
    price: 89.00,
    rating: 4.8,
    reviewsCount: 156,
    imageUrl:
        'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=600',
    carbonImpact: 'Saving 2.4kg CO2 vs. Standard Denim',
    carbonImpactBadge: 'A+',
    description:
        'Meticulously crafted from 100% recycled denim fibers. This jacket combines timeless style with modern ethical manufacturing, reducing water waste and carbon emissions. A durable, eco-friendly essential built to last for generations while supporting fair labor practices.',
    tags: ['Recycled Denim', 'Ethically Made'],
    detailImages: [
      'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=600',
      'https://images.unsplash.com/photo-1516257984-b1b4d707412e?w=600',
    ],
    isCarbonNeutral: true,
  ),
  Product(
    id: 'cotton-tee',
    title: 'Organic Cotton Tee',
    category: 'CHILDREN',
    price: 35.00,
    rating: 4.6,
    reviewsCount: 48,
    imageUrl:
        'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600',
    carbonImpact: 'Saving 0.8kg CO2 vs. Synthetic Tee',
    carbonImpactBadge: 'B',
    description:
        'A super soft, hypoallergenic t-shirt made from 100% organic combed cotton. GOTS certified, it\'s gentle on children\'s skin and the environment, and made to withstand endless adventures.',
    tags: ['100% Organic', 'GOTS Certified', 'Non-Toxic'],
    detailImages: [
      'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600',
      'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600',
    ],
    isCarbonNeutral: true,
  ),
];
