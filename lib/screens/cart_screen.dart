import 'package:flutter/material.dart';
import '../state/app_state.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final appState = AppStateProvider.of(context);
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

              // Cart Items List
              Expanded(
                child: appState.cartItems.isEmpty
                    ? _buildEmptyCart(context)
                    : ListView.builder(
                        itemCount: appState.cartItems.length,
                        itemBuilder: (context, index) {
                          final item = appState.cartItems[index];
                          return _buildCartItemCard(context, item);
                        },
                      ),
              ),

              // Checkout Calculations Section
              if (appState.cartItems.isNotEmpty) _buildSummaryCard(context),
            ],
          ),
        ),
      ),
    );
  }

  // Widget builder for Empty Cart view
  Widget _buildEmptyCart(BuildContext context) {
    final appState = AppStateProvider.of(context);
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
              appState.changeTab(0); // Take user back to catalog Home tab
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
    final appState = AppStateProvider.of(context);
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
                  appState.removeFromCart(item.product, size: item.size);
                },
              ),
              Row(
                children: [
                  // Minus Button
                  GestureDetector(
                    onTap: () {
                      appState.updateQuantity(item.product, item.size, item.quantity - 1);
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
                      appState.updateQuantity(item.product, item.size, item.quantity + 1);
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
    final appState = AppStateProvider.of(context);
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
          _buildSummaryRow(context, 'Subtotal', '\$${appState.subtotal.toStringAsFixed(2)}'),
          const SizedBox(height: 8),
          _buildSummaryRow(
            context,
            'Carbon-Offset Shipping',
            appState.shippingFee == 0.0 ? 'FREE' : '\$${appState.shippingFee.toStringAsFixed(2)}',
            valueColor: appState.shippingFee == 0.0 ? Colors.green : null,
          ),
          const SizedBox(height: 8),
          _buildSummaryRow(context, 'Eco Tax (8%)', '\$${appState.tax.toStringAsFixed(2)}'),
          const SizedBox(height: 12),
          Divider(color: theme.dividerColor.withOpacity(0.1), height: 1),
          const SizedBox(height: 12),
          _buildSummaryRow(
            context,
            'Total Amount',
            '\$${appState.total.toStringAsFixed(2)}',
            isBold: true,
            fontSize: 17,
          ),
          const SizedBox(height: 16),
          // Place Order Button
          GestureDetector(
            onTap: () {
              // Show beautiful order confirmation
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (context) => AlertDialog(
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                  title: const Row(
                    children: [
                      Icon(Icons.check_circle_outline, color: Colors.green, size: 28),
                      SizedBox(width: 8),
                      Text('Order Placed!'),
                    ],
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Thank you for shopping sustainably at Carbon Cloth!',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Your total purchase of \$${appState.total.toStringAsFixed(2)} has successfully offset standard manufacturing carbon emissions.',
                        style: const TextStyle(height: 1.4),
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        '♻ 2.4kg of CO2 has been offset for this delivery.',
                        style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ],
                  ),
                  actions: [
                    TextButton(
                      child: const Text('Back to Home', style: TextStyle(color: Colors.green)),
                      onPressed: () {
                        Navigator.pop(context);
                        appState.clearCart();
                        appState.changeTab(0); // Navigate back to home
                      },
                    ),
                  ],
                ),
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
}
