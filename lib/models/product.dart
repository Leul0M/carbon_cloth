class Product {
  final String id;
  final String title;
  final String category; // Men, Women, Children, Unisex, Outerwear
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
}

// Global list of mock products matching screenshots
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
    description: 'A premium, sustainably sourced hoodie made from organic hemp and cotton fibers. Breathable, durable, and naturally soft, it features a minimalist streetwear silhouette designed for everyday comfort and style.',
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
    imageUrl: 'https://images.unsplash.com/photo-1595777457583-95e059d581b8?w=600',
    carbonImpact: 'Saving 3.1kg CO2 vs. Synthetic Dress',
    carbonImpactBadge: 'A+',
    description: 'Crafted from pure European flax, this breathable linen dress features a relaxed, elegant drape. Dyed using non-toxic, eco-friendly plant pigments, it\'s perfect for warm weather and circular fashion advocates.',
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
    category: 'OUTERWEAR', // Matches product details screenshot. Displayed as UNISEX on home lists.
    price: 89.00, // Matches $89.00 details screenshot and checkout.
    rating: 4.8,
    reviewsCount: 156,
    imageUrl: 'https://images.unsplash.com/photo-1576995853123-5a10305d93c0?w=600',
    carbonImpact: 'Saving 2.4kg CO2 vs. Standard Denim',
    carbonImpactBadge: 'A+',
    description: 'Meticulously crafted from 100% recycled denim fibers. This jacket combines timeless style with modern ethical manufacturing, reducing water waste and carbon emissions. A durable, eco-friendly essential built to last for generations while supporting fair labor practices.',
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
    imageUrl: 'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600',
    carbonImpact: 'Saving 0.8kg CO2 vs. Synthetic Tee',
    carbonImpactBadge: 'B',
    description: 'A super soft, hypoallergenic t-shirt made from 100% organic combed cotton. GOTS certified, it\'s gentle on children\'s skin and the environment, and made to withstand endless adventures.',
    tags: ['100% Organic', 'GOTS Certified', 'Non-Toxic'],
    detailImages: [
      'https://images.unsplash.com/photo-1521572267360-ee0c2909d518?w=600',
      'https://images.unsplash.com/photo-1503342217505-b0a15ec3261c?w=600',
    ],
    isCarbonNeutral: true,
  ),
];
