import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/app_controller.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<AppController>();
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Row (Labled for Cart Screen)
              Row(
                children: [
                  Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.green.shade300, width: 1.5),
                    ),
                    child: const Center(
                      child: Icon(
                        Icons.eco,
                        size: 18,
                        color: Colors.green,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Cart Screen',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Inter',
                      color: theme.textTheme.titleLarge?.color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildFreeShippingTracker(context),

              // Cart Items List
              Expanded(
                child: Obx(() => controller.cartItems.isEmpty
                    ? _buildEmptyCart(context)
                    : ListView.builder(
                        itemCount: controller.cartItems.length,
                        itemBuilder: (context, index) {
                          final item = controller.cartItems[index];
                          return _buildCartItemCard(context, item);
                        },
                      )),
              ),

              // Checkout Calculations Section
              Obx(() => controller.cartItems.isNotEmpty ? _buildSummaryCard(context) : const SizedBox.shrink()),
            ],
          ),
        ),
      ),
    );
  }

  // Widget builder for Empty Cart view
  Widget _buildEmptyCart(BuildContext context) {
    final controller = Get.find<AppController>();
    final theme = Theme.of(context);

    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.green.shade50.withOpacity(0.5),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.shopping_bag_outlined,
              size: 72,
              color: Colors.green,
            ),
          ),
          const SizedBox(height: 24),
          const Text(
            'Your Cart is Empty',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40.0),
            child: Text(
              'Fill it with high-quality, eco-conscious apparel. Every purchase offsets carbon emissions.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: theme.hintColor.withOpacity(0.7),
                fontSize: 14,
                height: 1.5,
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: () {
              controller.changeTab(0); // Take user back to catalog Home tab
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.green.shade800,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(30),
              ),
              elevation: 2,
            ),
            child: const Text(
              'Browse Sustainable Apparels',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget builder for each item inside the Cart
  Widget _buildCartItemCard(BuildContext context, CartItem item) {
    final controller = Get.find<AppController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900 : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Row(
        children: [
          // Left Side Image
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Image.network(
              item.product.imageUrl,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
            ),
          ),
          const SizedBox(width: 16),

          // Middle info block
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.product.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                    fontFamily: 'Inter',
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(
                      'Size: ',
                      style: TextStyle(fontSize: 12, color: theme.hintColor),
                    ),
                    Text(
                      item.size,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: theme.textTheme.bodyLarge?.color,
                      ),
                    ),
                    const SizedBox(width: 16),
                    // Carbon neutral small tag
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                        color: isDark ? Colors.green.shade900.withOpacity(0.3) : Colors.green.shade50,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.eco, size: 10, color: Colors.green),
                          SizedBox(width: 2),
                          Text(
                            'Eco',
                            style: TextStyle(fontSize: 9, color: Colors.green, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '\$${item.product.price.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                    fontFamily: 'Inter',
                  ),
                ),
              ],
            ),
          ),

          // Right Side Quantity Controls & Delete
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              IconButton(
                icon: Icon(Icons.delete_outline, color: Colors.red.shade400, size: 20),
                onPressed: () {
                  controller.removeFromCart(item.product, size: item.size);
                },
              ),
              Row(
                children: [
                  // Minus Button
                  GestureDetector(
                    onTap: () {
                      controller.updateQuantity(item.product, item.size, item.quantity - 1);
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? Colors.black38 : Colors.grey.shade200,
                      ),
                      child: const Center(
                        child: Icon(Icons.remove, size: 14),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    '${item.quantity}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(width: 10),
                  // Plus Button
                  GestureDetector(
                    onTap: () {
                      controller.updateQuantity(item.product, item.size, item.quantity + 1);
                    },
                    child: Container(
                      width: 28,
                      height: 28,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isDark ? Colors.black38 : Colors.grey.shade200,
                      ),
                      child: const Center(
                        child: Icon(Icons.add, size: 14),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  // Widget builder for the totals calculation block at the bottom
  Widget _buildSummaryCard(BuildContext context) {
    final controller = Get.find<AppController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16.0),
      decoration: BoxDecoration(
        color: isDark ? Colors.grey.shade900.withOpacity(0.8) : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: theme.dividerColor.withOpacity(0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Order Summary',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              fontFamily: 'Inter',
            ),
          ),
          const SizedBox(height: 12),
          _buildSummaryRow(context, 'Subtotal', '\$${controller.subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _buildSummaryRow(
            context,
            'Carbon-Offset Shipping',
            controller.shippingFee == 0.0 ? 'FREE' : '\$${controller.shippingFee.toStringAsFixed(2)}',
            valueColor: controller.shippingFee == 0.0 ? Colors.green : null,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(context, 'Eco Tax (8%)', '\$${controller.tax.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          Divider(color: theme.dividerColor.withOpacity(0.1), height: 1),
          const SizedBox(height: 12),
          _buildSummaryRow(
            context,
            'Total Amount',
            '\$${controller.total.toStringAsFixed(2)}',
            isBold: true,
            fontSize: 17,
          ),
          const SizedBox(height: 16),
          // Place Order Button
          GestureDetector(
            onTap: () {
              // Show beautiful order confirmation
              showGeneralDialog(
                context: context,
                barrierDismissible: false,
                barrierLabel: 'Checkout Success',
                transitionDuration: const Duration(milliseconds: 300),
                pageBuilder: (context, anim1, anim2) => const SizedBox.shrink(),
                transitionBuilder: (context, anim1, anim2, child) {
                  final double cur = anim1.value;
                  return Transform.scale(
                    scale: 0.8 + 0.2 * cur,
                    child: Opacity(
                      opacity: cur,
                      child: Dialog(
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                        elevation: 10,
                        backgroundColor: isDark ? const Color(0xFF1E1E1E) : Colors.white,
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              // Eco Checkmark Icon Badge
                              Container(
                                width: 72,
                                height: 72,
                                decoration: BoxDecoration(
                                  color: Colors.green.shade50,
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.green.shade300, width: 2),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.green.withOpacity(0.15),
                                      blurRadius: 12,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: Icon(Icons.check, color: Colors.green, size: 40),
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Order Placed!',
                                style: TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                  fontFamily: 'Inter',
                                  color: theme.textTheme.titleLarge?.color,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Thank you for choosing circular fashion.',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: theme.hintColor,
                                ),
                              ),
                              const SizedBox(height: 24),
                              
                              // Carbon Offset Certificate Card
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: isDark ? Colors.grey.shade900 : const Color(0xFFF4FBF7),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: isDark ? Colors.green.shade900.withOpacity(0.4) : Colors.green.shade100,
                                    width: 1,
                                  ),
                                ),
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Icon(Icons.eco, color: Colors.green.shade600, size: 20),
                                        const SizedBox(width: 8),
                                        const Text(
                                          'Offset Certificate',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                            color: Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Divider(color: isDark ? Colors.grey.shade900 : Colors.green.shade100, height: 1),
                                    const SizedBox(height: 12),
                                    _buildCertificateRow(context, 'Total Paid', '\$${controller.total.toStringAsFixed(2)}'),
                                    const SizedBox(height: 8),
                                    _buildCertificateRow(context, 'CO2 Offset', '2.4 kg'),
                                    const SizedBox(height: 8),
                                    _buildCertificateRow(context, 'Project Supported', 'Rainforest Preservation'),
                                    const SizedBox(height: 8),
                                    _buildCertificateRow(context, 'Impact Status', 'Verified Carbon Standard (VCS)', isGreen: true),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 24),
                              
                              // Back to Home Button
                              SizedBox(
                                width: double.infinity,
                                height: 50,
                                child: ElevatedButton(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.green.shade800,
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(14),
                                    ),
                                    elevation: 0,
                                  ),
                                  onPressed: () {
                                    Navigator.pop(context);
                                    controller.clearCart();
                                    controller.changeTab(0);
                                  },
                                  child: const Text(
                                    'Back to Catalog',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            child: Container(
              width: double.infinity,
              height: 50,
              decoration: BoxDecoration(
                color: isDark ? Colors.green.shade800 : Colors.black,
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Center(
                child: Text(
                  'Place Carbon Neutral Order',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    BuildContext context,
    String label,
    String value, {
    bool isBold = false,
    double fontSize = 13,
    Color? valueColor,
  }) {
    final theme = Theme.of(context);
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            color: isBold ? theme.textTheme.titleMedium?.color : theme.hintColor.withOpacity(0.8),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: isBold ? FontWeight.bold : FontWeight.w600,
            color: valueColor ?? theme.textTheme.titleMedium?.color,
          ),
        ),
      ],
    );
  }

  Widget _buildFreeShippingTracker(BuildContext context) {
    final controller = Get.find<AppController>();
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    if (controller.cartItems.isEmpty) return const SizedBox.shrink();

    const double threshold = 100.0;
    final double subtotal = controller.subtotal;
    final double progress = (subtotal / threshold).clamp(0.0, 1.0);
    final double remaining = threshold - subtotal;
    final isFree = subtotal >= threshold;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? Colors.green.shade900.withOpacity(0.2) : Colors.green.shade50.withOpacity(0.5),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.green.shade900 : Colors.green.shade100,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                isFree ? Icons.local_shipping : Icons.local_shipping_outlined,
                color: isDark ? Colors.green.shade300 : Colors.green.shade800,
                size: 18,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isFree
                      ? 'Congratulations! You qualify for Free Carbon-Neutral Shipping.'
                      : 'Add \$${remaining.toStringAsFixed(2)} more for FREE Carbon-Neutral Shipping!',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.green.shade300 : Colors.green.shade800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 6,
              backgroundColor: isDark ? Colors.grey.shade900 : Colors.grey.shade200,
              valueColor: AlwaysStoppedAnimation<Color>(
                isFree ? Colors.green.shade600 : Colors.green.shade700,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCertificateRow(BuildContext context, String label, String value, {bool isGreen = false}) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: theme.hintColor.withOpacity(0.8),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isGreen
                  ? Colors.green
                  : (isDark ? Colors.grey.shade300 : Colors.black87),
            ),
          ),
        ),
      ],
    );
  }
}
