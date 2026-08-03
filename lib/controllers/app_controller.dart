import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/database_helper.dart';

// ─── Cart Item ─────────────────────────────────────────────────────────────────
class CartItem {
  final Product product;
  int quantity;
  String size;

  CartItem({
    required this.product,
    this.quantity = 1,
    this.size = 'M',
  });
}

// ─── Load State Enum ───────────────────────────────────────────────────────────
enum ProductLoadState { idle, loading, loaded, error }

// ─── App Controller ────────────────────────────────────────────────────────────
class AppController extends GetxController {
  // ── Theme ──────────────────────────────────────────────────────────────────
  final Rx<ThemeMode> themeMode = ThemeMode.light.obs;

  void toggleTheme(bool isDark) {
    themeMode.value = isDark ? ThemeMode.dark : ThemeMode.light;
    Get.changeThemeMode(themeMode.value);
  }

  // ── Navigation ─────────────────────────────────────────────────────────────
  final RxInt currentTabIndex = 0.obs;

  void changeTab(int index) {
    currentTabIndex.value = index;
  }

  // ── Products (API-backed with SQLite Cache) ────────────────────────────────
  final RxList<Product> products = <Product>[].obs;
  final Rx<ProductLoadState> loadState = ProductLoadState.idle.obs;
  final RxString errorMessage = ''.obs;

  bool get isLoading => loadState.value == ProductLoadState.loading;
  bool get hasError => loadState.value == ProductLoadState.error;
  bool get hasProducts => products.isNotEmpty;

  @override
  void onInit() {
    super.onInit();
    _loadFromDatabase();
  }

  /// Loads cached products and cart items from SQLite.
  Future<void> _loadFromDatabase() async {
    try {
      final cachedProducts = await DatabaseHelper.getProducts();
      if (cachedProducts.isNotEmpty) {
        products.assignAll(cachedProducts);
        loadState.value = ProductLoadState.loaded;
      }

      final cartRecords = await DatabaseHelper.getCartWithProducts();
      final loadedCartItems = cartRecords.map((row) {
        final product = Product(
          id: row['product_id'] as String,
          title: row['title'] as String,
          category: row['category'] as String,
          price: (row['price'] as num).toDouble(),
          rating: (row['rating'] as num).toDouble(),
          reviewsCount: row['reviewsCount'] as int,
          imageUrl: row['imageUrl'] as String,
          carbonImpact: row['carbonImpact'] as String,
          carbonImpactBadge: row['carbonImpactBadge'] as String,
          description: row['description'] as String,
          tags: List<String>.from(jsonDecode(row['tags'] as String)),
          detailImages: List<String>.from(jsonDecode(row['detailImages'] as String)),
          isCarbonNeutral: (row['isCarbonNeutral'] as int) == 1,
        );
        return CartItem(
          product: product,
          quantity: row['quantity'] as int,
          size: row['size'] as String,
        );
      }).toList();

      cartItems.assignAll(loadedCartItems);
    } catch (e) {
      debugPrint('Error loading cached database data: $e');
    }
  }

  /// Fetches 20 products from FakeStore API. Saves to SQLite and falls back to SQLite cache on error.
  Future<void> fetchProducts({bool forceRefresh = false}) async {
    // If we already have products and we aren't forcing a refresh, skip the API call
    if (products.isNotEmpty && !forceRefresh) return;

    if (products.isEmpty) {
      loadState.value = ProductLoadState.loading;
    }
    errorMessage.value = '';

    try {
      final fetched = await ApiService.fetchProducts(limit: 20);
      
      // Cache fetched products in SQLite
      await DatabaseHelper.saveProducts(fetched);
      
      products.assignAll(fetched);
      loadState.value = ProductLoadState.loaded;
    } catch (e) {
      errorMessage.value = e.toString();
      
      // If we don't have products in memory, try to load from SQLite cache
      if (products.isEmpty) {
        final cached = await DatabaseHelper.getProducts();
        if (cached.isNotEmpty) {
          products.assignAll(cached);
          loadState.value = ProductLoadState.loaded;
        } else {
          // Fall back to offline static mock products so the UI is never empty
          products.assignAll(mockProducts);
          loadState.value = ProductLoadState.error;
        }
      } else {
        // Keep the displayed cached products and mark as error to allow error banner display
        loadState.value = ProductLoadState.error;
      }
    }
  }

  // ── Favorites ──────────────────────────────────────────────────────────────
  final RxSet<String> favorites = <String>{}.obs;

  bool isFavorite(String productId) => favorites.contains(productId);

  void toggleFavorite(String productId) {
    if (favorites.contains(productId)) {
      favorites.remove(productId);
    } else {
      favorites.add(productId);
    }
  }

  // ── Cart ───────────────────────────────────────────────────────────────────
  final RxList<CartItem> cartItems = <CartItem>[].obs;

  int get cartCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      cartItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));

  double get shippingFee => cartItems.isEmpty ? 0.0 : (subtotal > 100.0 ? 0.0 : 8.50);

  double get tax => subtotal * 0.08; // 8% sales tax

  double get total => subtotal + shippingFee + tax;

  void addToCart(Product product, {String size = 'M', int qty = 1}) async {
    // Ensure product metadata is stored in SQLite first to avoid inner join drops
    await DatabaseHelper.saveProducts([product]);

    final index = cartItems.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index >= 0) {
      cartItems[index].quantity += qty;
      cartItems.refresh(); // trigger Obx rebuild
      await DatabaseHelper.updateCartItemQty(product.id, size, cartItems[index].quantity);
    } else {
      cartItems.add(CartItem(product: product, quantity: qty, size: size));
      await DatabaseHelper.saveCartItem(product.id, size, qty);
    }
  }

  void removeFromCart(Product product, {String size = 'M'}) async {
    cartItems.removeWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    await DatabaseHelper.removeCartItem(product.id, size);
  }

  void updateQuantity(Product product, String size, int newQty) async {
    if (newQty <= 0) {
      removeFromCart(product, size: size);
      return;
    }
    final index = cartItems.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    if (index >= 0) {
      cartItems[index].quantity = newQty;
      cartItems.refresh(); // trigger Obx rebuild
      await DatabaseHelper.updateCartItemQty(product.id, size, newQty);
    }
  }

  void clearCart() async {
    cartItems.clear();
    await DatabaseHelper.clearCart();
  }
}
