import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/product.dart';
import '../services/api_service.dart';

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

  // ── Products (API-backed) ──────────────────────────────────────────────────
  final RxList<Product> products = <Product>[].obs;
  final Rx<ProductLoadState> loadState = ProductLoadState.idle.obs;
  final RxString errorMessage = ''.obs;

  bool get isLoading => loadState.value == ProductLoadState.loading;
  bool get hasError => loadState.value == ProductLoadState.error;
  bool get hasProducts => products.isNotEmpty;

  /// Fetches 20 products from FakeStore API. Called once on app startup.
  Future<void> fetchProducts({bool forceRefresh = false}) async {
    if (loadState.value == ProductLoadState.loaded && !forceRefresh) return;

    loadState.value = ProductLoadState.loading;
    errorMessage.value = '';

    try {
      final fetched = await ApiService.fetchProducts(limit: 20);
      products.assignAll(fetched);
      loadState.value = ProductLoadState.loaded;
    } catch (e) {
      errorMessage.value = e.toString();
      loadState.value = ProductLoadState.error;
      // Fall back to mock products so the UI is never completely empty
      if (products.isEmpty) {
        products.assignAll(mockProducts);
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

  void addToCart(Product product, {String size = 'M', int qty = 1}) {
    final index = cartItems.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index >= 0) {
      cartItems[index].quantity += qty;
      cartItems.refresh(); // trigger Obx rebuild
    } else {
      cartItems.add(CartItem(product: product, quantity: qty, size: size));
    }
  }

  void removeFromCart(Product product, {String size = 'M'}) {
    cartItems.removeWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
  }

  void updateQuantity(Product product, String size, int newQty) {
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
    }
  }

  void clearCart() {
    cartItems.clear();
  }
}
