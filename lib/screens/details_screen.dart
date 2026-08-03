import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../controllers/app_controller.dart';

class DetailsScreen extends StatefulWidget {
  final Product product;
  const DetailsScreen({super.key, required this.product});

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  int _currentCarouselIndex = 0;
  String _selectedSize = 'M';
  int _quantity = 1;
  int _activeEcoTab = 0;

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isFav = controller.isFavorite(widget.product.id);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: theme.iconTheme.color),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Product Details',
          style: TextStyle(
            color: theme.textTheme.titleLarge?.color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
            fontFamily: 'Inter',
          ),
        ),
        actions: [
          // Logo icon in app bar
          Container(
            width: 28,
            height: 28,
            margin: const EdgeInsets.only(right: 12),
            decoration: BoxDecoration(
              color: Colors.green.shade50,
              shape: BoxShape.circle,
              border: Border.all(color: Colors.green.shade300, width: 1),
            ),
            child: const Center(
              child: Icon(
                Icons.eco,
                size: 15,
                color: Colors.green,
              ),
            ),
          ),
          // Avatar
          const Padding(
            padding: EdgeInsets.only(right: 16.0),
            child: CircleAvatar(
              radius: 16,
              backgroundImage: NetworkImage(
                'https://images.unsplash.com/photo-1544005313-94ddf0286df2?w=150',
              ),
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Carousel Section
            Stack(
              children: [
                Container(
                  height: 360,
                  margin: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Hero(
                    tag: 'product-image-${widget.product.id}',
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(24.0),
                      child: PageView.builder(
                      itemCount: widget.product.detailImages.length,
                      onPageChanged: (index) {
                        setState(() {
                          _currentCarouselIndex = index;
                        });
                      },
                      itemBuilder: (context, index) {
                        return Image.network(
                          widget.product.detailImages[index],
                          fit: BoxFit.cover,
                          width: double.infinity,
                          loadingBuilder: (context, child, loadingProgress) {
                            if (loadingProgress == null) return child;
                            return Container(
                              color: Colors.grey.shade100,
                              child: const Center(
                                child: CircularProgressIndicator(strokeWidth: 2),
                              ),
                            );
                          },
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: Colors.grey.shade200,
                              child: const Icon(Icons.image_not_supported, size: 50, color: Colors.grey),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ),
              ),
                // Carbon Neutral Floating Tag
                if (widget.product.isCarbonNeutral)
                  Positioned(
                    top: 16,
                    right: 32,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.9),
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.eco, size: 14, color: Colors.green),
                          SizedBox(width: 4),
                          Text(
                            'Carbon Neutral',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            // Carousel Indicator Dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                widget.product.detailImages.length,
                (index) => Container(
                  width: _currentCarouselIndex == index ? 18 : 6,
                  height: 6,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: _currentCarouselIndex == index
                        ? (isDark ? Colors.green.shade400 : Colors.black)
                        : (isDark ? Colors.grey.shade700 : Colors.grey.shade300),
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Product Details Content Area
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Category in Capital letters
                  Text(
                    widget.product.category.toUpperCase(),
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.1,
                      color: isDark ? Colors.green.shade300 : Colors.green.shade700,
                    ),
                  ),
                  const SizedBox(height: 4),

                  // Title, Price and Rating Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Product Title
                      Expanded(
                        child: Text(
                          widget.product.title,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Inter',
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Price & Rating Column
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            '\$${widget.product.price.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Inter',
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(Icons.star, color: Colors.amber, size: 16),
                              const SizedBox(width: 2),
                              Text(
                                '${widget.product.rating} ',
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                '(${widget.product.reviewsCount})',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.hintColor,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Green Carbon Impact Container
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16.0),
                    decoration: BoxDecoration(
                      color: isDark ? Colors.green.shade900.withOpacity(0.3) : const Color(0xFFE8F5E9),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.green.shade900 : Colors.green.shade100,
                        width: 1,
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Carbon Impact',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: isDark ? Colors.green.shade300 : const Color(0xFF2E7D32),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                widget.product.carbonImpact,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.green.shade200 : const Color(0xFF1B5E20),
                                ),
                              ),
                            ],
                          ),
                        ),
                        // Circular Rating Badge (e.g. A+)
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark ? Colors.green.shade300 : const Color(0xFF2E7D32),
                              width: 2,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              widget.product.carbonImpactBadge,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                                color: isDark ? Colors.green.shade300 : const Color(0xFF2E7D32),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Size and Quantity Selector Section
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Select Size',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: ['S', 'M', 'L', 'XL'].map((size) {
                              final isSelected = _selectedSize == size;
                              return GestureDetector(
                                onTap: () => setState(() => _selectedSize = size),
                                child: Container(
                                  margin: const EdgeInsets.only(right: 8),
                                  width: 40,
                                  height: 40,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: isSelected
                                        ? (isDark ? Colors.green.shade800 : Colors.black)
                                        : (isDark ? Colors.grey.shade900 : Colors.grey.shade100),
                                    border: isSelected
                                        ? Border.all(color: Colors.green.shade400, width: 2)
                                        : Border.all(color: theme.dividerColor.withOpacity(0.1)),
                                  ),
                                  child: Center(
                                    child: Text(
                                      size,
                                      style: TextStyle(
                                        color: isSelected
                                            ? Colors.white
                                            : (isDark ? Colors.grey.shade300 : Colors.black87),
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                      
                      // Quantity Selector
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Quantity',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                            decoration: BoxDecoration(
                              color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                              borderRadius: BorderRadius.circular(24),
                              border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                            ),
                            child: Row(
                              children: [
                                GestureDetector(
                                  onTap: () {
                                    if (_quantity > 1) {
                                      setState(() => _quantity--);
                                    }
                                  },
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isDark ? Colors.black54 : Colors.white,
                                    child: Icon(Icons.remove, size: 14, color: isDark ? Colors.white : Colors.black),
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12.0),
                                  child: Text(
                                    '$_quantity',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                                GestureDetector(
                                  onTap: () => setState(() => _quantity++),
                                  child: CircleAvatar(
                                    radius: 16,
                                    backgroundColor: isDark ? Colors.black54 : Colors.white,
                                    child: Icon(Icons.add, size: 14, color: isDark ? Colors.white : Colors.black),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),

                  // Description
                  const Text(
                    'The Conscious Choice',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    widget.product.description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.5,
                      color: theme.hintColor.withOpacity(0.8),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Eco Impact Tabs
                  const Text(
                    'Environmental Details',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      _buildEcoTabTitle(0, '🌿 Sourcing'),
                      const SizedBox(width: 8),
                      _buildEcoTabTitle(1, '📉 Impact'),
                      const SizedBox(width: 8),
                      _buildEcoTabTitle(2, '🧼 Care'),
                    ],
                  ),
                  const SizedBox(height: 12),
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(16),
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey.shade900.withOpacity(0.5) : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                    ),
                    child: _buildEcoTabContent(),
                  ),
                  const SizedBox(height: 24),

                  // Eco/Details tag pills
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: widget.product.tags.map((tag) {
                      IconData tagIcon = Icons.eco;
                      if (tag.contains('Recycled') || tag.contains('Hemp')) {
                        tagIcon = Icons.recycling;
                      } else if (tag.contains('Ethically')) {
                        tagIcon = Icons.handshake;
                      }
                      return Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: theme.dividerColor.withOpacity(0.05),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(tagIcon, size: 16, color: Colors.green.shade600),
                            const SizedBox(width: 6),
                            Text(
                              tag,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: isDark ? Colors.grey.shade300 : Colors.black87,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 100), // Spacing for bottom floating bar
                ],
              ),
            ),
          ],
        ),
      ),
      // Bottom Persistent Button Bar
      bottomSheet: Container(
        padding: const EdgeInsets.only(left: 20, right: 20, bottom: 24, top: 12),
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(
              color: theme.dividerColor.withOpacity(0.05),
              width: 1,
            ),
          ),
        ),
        child: Row(
          children: [
            // Favorites Heart Toggle Button
            GestureDetector(
              onTap: () {
              controller.toggleFavorite(widget.product.id);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      isFav ? 'Removed from favorites' : 'Added to favorites!',
                    ),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
              child: Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: isDark ? Colors.grey.shade900 : Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: theme.dividerColor.withOpacity(0.1)),
                ),
                child: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? Colors.red : (isDark ? Colors.grey.shade400 : Colors.black87),
                ),
              ),
            ),
            const SizedBox(width: 16),

            Expanded(
              child: GestureDetector(
              onTap: () {
                controller.addToCart(widget.product, size: _selectedSize, qty: _quantity);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: Colors.green.shade700,
                    content: Row(
                      children: [
                        const Icon(Icons.check_circle, color: Colors.white),
                        const SizedBox(width: 8),
                        Text('$_quantity x ${widget.product.title} ($_selectedSize) added to Cart!'),
                      ],
                    ),
                    action: SnackBarAction(
                      label: 'View Cart',
                      textColor: Colors.white,
                      onPressed: () {
                        // Pop back to main and navigate to Cart tab
                        Navigator.popUntil(context, (route) => route.isFirst);
                        controller.changeTab(2);
                      },
                    ),
                  ),
                );
                },
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: isDark ? Colors.green.shade800 : Colors.black,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.shopping_bag_outlined, color: Colors.white),
                      const SizedBox(width: 10),
                      Text(
                        'Add to Cart — \$${(widget.product.price * _quantity).toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEcoTabTitle(int index, String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isSelected = _activeEcoTab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _activeEcoTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? Colors.green.shade900.withOpacity(0.4) : Colors.green.shade50)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected
                  ? (isDark ? Colors.green.shade900 : Colors.green.shade200)
                  : Colors.transparent,
            ),
          ),
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? Colors.green.shade300 : Colors.green.shade800)
                    : (isDark ? Colors.grey.shade400 : Colors.black54),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEcoTabContent() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    
    final String materialDetails;
    final String impactDetails;
    final String careDetails;
    
    if (widget.product.id == 'hemp-hoodie') {
      materialDetails = 'Made from 55% Organic Hemp fiber and 45% certified Organic Cotton. Hemp grows without pesticides and requires 50% less water than traditional cotton.';
      impactDetails = 'Saves 1.8kg of CO2 emissions. Zero synthetic microfibers released during washing. Biodegradable dye extracts from plant leaves.';
      careDetails = 'Machine wash cold on gentle cycle. Use eco-friendly liquid detergent. Line dry to save 0.4kg CO2 per laundry cycle. Do not bleach.';
    } else if (widget.product.id == 'linen-dress') {
      materialDetails = 'Crafted from 100% European flax linen. Flax is naturally pest-resistant and requires no artificial irrigation, relying entirely on natural rainwater.';
      impactDetails = 'Saves 3.1kg of CO2 compared to polyester dresses. Dyed using local plant pigments in a closed-loop water recycled facility.';
      careDetails = 'Wash in cool water. Hang or lay flat to dry to avoid creasing and eliminate the energy footprint of tumble drying. Iron while damp on medium.';
    } else if (widget.product.id == 'denim-jacket') {
      materialDetails = 'Made from 100% recycled cotton denim sourced from post-consumer garments. Spinning recycled fibers preserves soil nutrients and skips the cultivation phase entirely.';
      impactDetails = 'Saves 2.4kg of CO2 and saves over 2,000 liters of water compared to standard denim manufacturing. Trimmed with recycled metal buttons.';
      careDetails = 'Wash inside out, rarely (spot clean when possible). Hand wash cold or use front-load washers on short cycle. Line dry to maintain denim structure.';
    } else { // cotton-tee
      materialDetails = '100% GOTS certified organic combed cotton. Cultivated under strict guidelines that ban toxic synthetic pesticides and chemical fertilizers.';
      impactDetails = 'Saves 0.8kg of CO2 emissions. Fully circular design that is 100% compostable and biodegradable at the end of its lifecycle.';
      careDetails = 'Wash cold with similar colors. Skip fabric softeners as they coat organic fibers. Tumble dry low or line dry. Warm iron if needed.';
    }

    switch (_activeEcoTab) {
      case 0:
        return Text(
          materialDetails,
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: isDark ? Colors.grey.shade300 : Colors.black87,
          ),
        );
      case 1:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              impactDetails,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: isDark ? Colors.grey.shade300 : Colors.black87,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              '♻ Carbon neutral certified production process.',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        );
      case 2:
        return Text(
          careDetails,
          style: TextStyle(
            fontSize: 13,
            height: 1.5,
            color: isDark ? Colors.grey.shade300 : Colors.black87,
          ),
        );
      default:
        return const SizedBox.shrink();
    }
  }
}
