import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;
import '../models/product.dart';
import '../models/user.dart';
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

  // ── Authentication ────────────────────────────────────────────────────────
  final RxBool isLoggedIn = false.obs;
  final Rxn<User> currentUser = Rxn<User>();
  final RxBool isAuthLoading = false.obs;
  final RxString authError = ''.obs;

  Future<void> checkSavedSession() async {
    try {
      final sessionJson = await DatabaseHelper.getSession();
      if (sessionJson != null) {
        final Map<String, dynamic> userMap = jsonDecode(sessionJson) as Map<String, dynamic>;
        currentUser.value = User.fromJson(userMap);
        isLoggedIn.value = true;
      }
    } catch (e) {
      debugPrint('Error checking saved session: $e');
    }
  }

  Future<bool> login(String username, String password) async {
    isAuthLoading.value = true;
    authError.value = '';
    try {
      // 1. Check local database first (for custom signup persistence)
      final localUserMap = await DatabaseHelper.getLocalUser(username);
      if (localUserMap != null) {
        if (localUserMap['password'] == password) {
          final user = User(
            id: 'local_${username.hashCode}',
            username: username,
            email: localUserMap['email'] as String? ?? '',
            firstName: localUserMap['firstName'] as String? ?? '',
            lastName: localUserMap['lastName'] as String? ?? '',
            token: 'local_token_${DateTime.now().millisecondsSinceEpoch}',
          );
          currentUser.value = user;
          isLoggedIn.value = true;
          await DatabaseHelper.saveSession(jsonEncode(user.toJson()));
          isAuthLoading.value = false;
          return true;
        } else {
          throw Exception('Incorrect password');
        }
      }

      // 2. Call FakeStore API login with offline fallback
      try {
        final token = await ApiService.login(username, password);

        // 3. FakeStore login returns only a token. Fetch user profile from mock list
        // to display real first/last names.
        String email = '$username@example.com';
        String fName = username;
        String lName = 'User';

        try {
          final response = await http
              .get(Uri.parse('https://fakestoreapi.com/users'))
              .timeout(const Duration(seconds: 8));
          if (response.statusCode == 200) {
            final List<dynamic> users = jsonDecode(response.body) as List<dynamic>;
            final apiUser = users.firstWhere(
              (u) => u['username'] == username,
              orElse: () => null,
            );
            if (apiUser != null) {
              final name = apiUser['name'] as Map<String, dynamic>? ?? {};
              email = apiUser['email']?.toString() ?? email;
              fName = name['firstname']?.toString() ?? fName;
              lName = name['lastname']?.toString() ?? lName;
            }
          }
        } catch (_) {
          // Fallback to username capitalization
        }

        final user = User(
          id: 'api_$username',
          username: username,
          email: email,
          firstName: fName.substring(0, 1).toUpperCase() + fName.substring(1),
          lastName: lName.substring(0, 1).toUpperCase() + lName.substring(1),
          token: token,
        );

        currentUser.value = user;
        isLoggedIn.value = true;
        await DatabaseHelper.saveSession(jsonEncode(user.toJson()));
        isAuthLoading.value = false;
        // Refresh products after login so home screen shows live data
        fetchProducts(forceRefresh: true);
        return true;
      } catch (apiError) {
        final errorStr = apiError.toString();
        if (errorStr.contains('SocketException') ||
            errorStr.contains('host lookup') ||
            errorStr.contains('ClientException') ||
            errorStr.contains('Failed host lookup') ||
            errorStr.contains('TimeoutException') ||
            apiError is TimeoutException) {
          // Fall back to offline validation for demo or generic accounts
          final user = User(
            id: 'offline_$username',
            username: username,
            email: '$username@example.com',
            firstName: username.substring(0, 1).toUpperCase() + username.substring(1),
            lastName: 'Offline',
            token: 'offline_token_${DateTime.now().millisecondsSinceEpoch}',
          );
          currentUser.value = user;
          isLoggedIn.value = true;
          await DatabaseHelper.saveSession(jsonEncode(user.toJson()));
          isAuthLoading.value = false;
          // Try to load cached products for offline mode
          fetchProducts(forceRefresh: false);
          return true;
        }
        rethrow;
      }
    } catch (e) {
      authError.value = e.toString().replaceAll('Exception: ', '');
      isAuthLoading.value = false;
      return false;
    }
  }

  Future<bool> register({
    required String email,
    required String username,
    required String password,
    required String firstName,
    required String lastName,
  }) async {
    isAuthLoading.value = true;
    authError.value = '';
    try {
      // 1. Validate against live API, catch connection failure to support offline signup
      try {
        await ApiService.register(
          email: email,
          username: username,
          password: password,
          firstName: firstName,
          lastName: lastName,
        );
      } catch (apiError) {
        debugPrint('API registration skipped/offline: $apiError');
      }

      // 2. Save credentials in SQLite to enable subsequent logins
      await DatabaseHelper.saveLocalUser(username, email, password, firstName, lastName);

      // 3. Automatically log the user in
      final user = User(
        id: 'local_${username.hashCode}',
        username: username,
        email: email,
        firstName: firstName,
        lastName: lastName,
        token: 'local_token_${DateTime.now().millisecondsSinceEpoch}',
      );

      currentUser.value = user;
      isLoggedIn.value = true;
      await DatabaseHelper.saveSession(jsonEncode(user.toJson()));
      isAuthLoading.value = false;
      return true;
    } catch (e) {
      authError.value = e.toString().replaceAll('Exception: ', '');
      isAuthLoading.value = false;
      return false;
    }
  }

  Future<void> logout() async {
    isAuthLoading.value = true;
    try {
      await DatabaseHelper.clearSession();
      clearCart();
      // Clear product cache so next login always shows fresh data
      products.clear();
      loadState.value = ProductLoadState.idle;
      errorMessage.value = '';
      isLoggedIn.value = false;
      currentUser.value = null;
      currentTabIndex.value = 0; // reset to home tab
    } catch (e) {
      debugPrint('Error during logout: $e');
    } finally {
      isAuthLoading.value = false;
    }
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
      await checkSavedSession();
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

    // Always show loading state when actively fetching
    loadState.value = ProductLoadState.loading;
    errorMessage.value = '';

    try {
      final fetched = await ApiService.fetchProducts(limit: 20);
      
      // Cache fetched products in SQLite
      await DatabaseHelper.saveProducts(fetched);
      
      products.assignAll(fetched);
      loadState.value = ProductLoadState.loaded;
    } catch (e) {
      errorMessage.value = e.toString();
      debugPrint('fetchProducts error: $e');
      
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
        // Keep the displayed products and mark as error to allow retry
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
