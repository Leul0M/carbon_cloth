import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';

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

enum ProductLoadState { idle, loading, loaded, error }

class AppState extends ChangeNotifier {
  // ─── Theme ────────────────────────────────────────────────────────────────
  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  void toggleTheme(bool isDark) {
    _themeMode = isDark ? ThemeMode.dark : ThemeMode.light;
    notifyListeners();
  }

  // ─── Navigation ───────────────────────────────────────────────────────────
  int _currentTabIndex = 0;
  int get currentTabIndex => _currentTabIndex;

  void changeTab(int index) {
    _currentTabIndex = index;
    notifyListeners();
  }

  // ─── Products (API-backed) ────────────────────────────────────────────────
  List<Product> _products = [];
  List<Product> get products => _products;

  ProductLoadState _loadState = ProductLoadState.idle;
  ProductLoadState get loadState => _loadState;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  bool get isLoading => _loadState == ProductLoadState.loading;
  bool get hasError => _loadState == ProductLoadState.error;
  bool get hasProducts => _products.isNotEmpty;

  /// Fetches 20 products from FakeStore API. Call once on app startup.
  Future<void> fetchProducts({bool forceRefresh = false}) async {
    if (_loadState == ProductLoadState.loaded && !forceRefresh) return;

    _loadState = ProductLoadState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _products = await ApiService.fetchProducts(limit: 20);
      _loadState = ProductLoadState.loaded;
    } catch (e) {
      _errorMessage = e.toString();
      _loadState = ProductLoadState.error;
      // Fall back to mock products so the UI is never completely empty
      if (_products.isEmpty) {
        _products = mockProducts;
      }
    }

    notifyListeners();
  }

  // ─── Favorites ────────────────────────────────────────────────────────────
  final Set<String> _favorites = {};
  Set<String> get favorites => _favorites;

  bool isFavorite(String productId) => _favorites.contains(productId);

  void toggleFavorite(String productId) {
    if (_favorites.contains(productId)) {
      _favorites.remove(productId);
    } else {
      _favorites.add(productId);
    }
    notifyListeners();
  }

  // ─── Cart ─────────────────────────────────────────────────────────────────
  final List<CartItem> _cartItems = [];
  List<CartItem> get cartItems => _cartItems;

  int get cartCount => _cartItems.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      _cartItems.fold(0.0, (sum, item) => sum + (item.product.price * item.quantity));

  double get shippingFee => _cartItems.isEmpty ? 0.0 : (subtotal > 100.0 ? 0.0 : 8.50);

  double get tax => subtotal * 0.08; // 8% sales tax

  double get total => subtotal + shippingFee + tax;

  void addToCart(Product product, {String size = 'M', int qty = 1}) {
    final index = _cartItems.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );

    if (index >= 0) {
      _cartItems[index].quantity += qty;
    } else {
      _cartItems.add(CartItem(product: product, quantity: qty, size: size));
    }
    notifyListeners();
  }

  void removeFromCart(Product product, {String size = 'M'}) {
    _cartItems.removeWhere((item) => item.product.id == product.id && item.size == size);
    notifyListeners();
  }

  void updateQuantity(Product product, String size, int newQty) {
    if (newQty <= 0) {
      removeFromCart(product, size: size);
      return;
    }
    final index = _cartItems.indexWhere(
      (item) => item.product.id == product.id && item.size == size,
    );
    if (index >= 0) {
      _cartItems[index].quantity = newQty;
      notifyListeners();
    }
  }

  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }
}

class AppStateProvider extends InheritedNotifier<AppState> {
  const AppStateProvider({
    super.key,
    required AppState super.notifier,
    required super.child,
  });

  static AppState of(BuildContext context) {
    final provider = context.dependOnInheritedWidgetOfExactType<AppStateProvider>();
    assert(provider != null, 'No AppStateProvider found in context');
    return provider!.notifier!;
  }
}
