import 'package:flutter/material.dart';
import '../models/models.dart';
import '../services/api_service.dart';

// ─────────────────────────────────────────────────────────────────────────────
//  AppState – ChangeNotifier toàn cục
// ─────────────────────────────────────────────────────────────────────────────

class AppState extends ChangeNotifier {
  // Singleton
  static final AppState _instance = AppState._internal();
  factory AppState() => _instance;
  AppState._internal();

  final _api = ApiService.instance;

  // ── Products ─────────────────────────────────────────────────────────────
  List<Product> _products = [];
  List<Product> _newProducts = [];
  List<Product> _saleProducts = [];

  bool _isLoadingProducts = false;
  String? _productsError;

  List<Product> get products => _products;
  List<Product> get newProducts => _newProducts;
  List<Product> get saleProducts => _saleProducts;

  bool get isLoadingProducts => _isLoadingProducts;
  String? get productsError => _productsError;

  List<Product> get inStockProducts =>
      _products.where((p) => p.quantity > 0).toList();

  // ── Categories ───────────────────────────────────────────────────────────
  List<ApiCategory> _rootCategories = [];
  List<ApiCategory> _categoryChildren = [];

  bool _isLoadingCategories = false;

  List<ApiCategory> get rootCategories => _rootCategories;
  List<ApiCategory> get categoryChildren => _categoryChildren;

  List<ApiCategory> get categories => _categoryChildren;

  bool get isLoadingCategories => _isLoadingCategories;

  // ── Slideshows ───────────────────────────────────────────────────────────
  List<ApiSlideshow> _slideshows = [];
  bool _isLoadingSlides = false;

  List<ApiSlideshow> get slideshows => _slideshows;
  bool get isLoadingSlides => _isLoadingSlides;

  // ── Cart ─────────────────────────────────────────────────────────────────
  List<CartItem> cartItems = [];

  void addToCart(Product product, String size, String color) {
    final existing = cartItems.where(
      (item) =>
          item.product.id == product.id &&
          item.selectedSize == size &&
          item.selectedColor == color,
    );

    if (existing.isNotEmpty) {
      existing.first.quantity++;
    } else {
      cartItems.add(
        CartItem(
          product: product,
          selectedSize: size,
          selectedColor: color,
        ),
      );
    }

    notifyListeners();
  }

  void removeFromCart(CartItem item) {
    cartItems.remove(item);
    notifyListeners();
  }

  void updateQuantity(CartItem item, int delta) {
    item.quantity += delta;

    if (item.quantity <= 0) {
      removeFromCart(item);
      return;
    }

    notifyListeners();
  }

  double get cartTotal {
    return cartItems.fold(
      0,
      (sum, item) => sum + item.product.price * item.quantity,
    );
  }

  int get cartCount {
    return cartItems.fold(
      0,
      (sum, item) => sum + item.quantity,
    );
  }

  // ── Orders ───────────────────────────────────────────────────────────────
  List<Order> orders = [];

  void createOrder({
    double? totalAmount,
    String status = 'Delivered',
  }) {
    if (cartItems.isEmpty) return;

    final now = DateTime.now();

    final order = Order(
      orderNumber: now.millisecondsSinceEpoch.toString(),
      date:
          '${now.day.toString().padLeft(2, '0')}-${now.month.toString().padLeft(2, '0')}-${now.year}',
      trackingNumber: 'TRK${now.millisecondsSinceEpoch}',
      quantity: cartCount,
      totalAmount: totalAmount ?? cartTotal,
      status: status,
      items: cartItems
          .map(
            (item) => CartItem(
              product: item.product,
              quantity: item.quantity,
              selectedSize: item.selectedSize,
              selectedColor: item.selectedColor,
            ),
          )
          .toList(),
      reviewed: false,
    );

    orders.insert(0, order);
    cartItems.clear();
    notifyListeners();
  }

  void markOrderReviewed(Order order) {
    order.reviewed = true;
    notifyListeners();
  }

  // ── Favorites ────────────────────────────────────────────────────────────
  List<Product> favoriteProducts = [];

  void toggleFavorite(Product product) {
    final exists = favoriteProducts.any((p) => p.id == product.id);

    if (exists) {
      favoriteProducts.removeWhere((p) => p.id == product.id);
      _setFavoriteEverywhere(product.id, false);
    } else {
      favoriteProducts.add(product);
      _setFavoriteEverywhere(product.id, true);
    }

    notifyListeners();
  }

  void _setFavoriteEverywhere(int productId, bool value) {
    for (final p in _products) {
      if (p.id == productId) p.isFavorite = value;
    }

    for (final p in _newProducts) {
      if (p.id == productId) p.isFavorite = value;
    }

    for (final p in _saleProducts) {
      if (p.id == productId) p.isFavorite = value;
    }

    for (final p in favoriteProducts) {
      if (p.id == productId) p.isFavorite = value;
    }
  }

  bool isFavorite(Product product) {
    return favoriteProducts.any((p) => p.id == product.id);
  }

  Future<void> loadProducts({bool force = false}) async {
    if (_isLoadingProducts) return;

    _isLoadingProducts = true;
    _productsError = null;
    notifyListeners();

    try {
      final Map<String, dynamic> home = await _api.fetchHome();

      final List<dynamic> newJson =
          List<dynamic>.from(home['newProducts'] ?? []);

      final List<dynamic> saleJson =
          List<dynamic>.from(home['saleProducts'] ?? []);

      _newProducts = newJson
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      _saleProducts = saleJson
          .map((e) => Product.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      _products = [
        ..._newProducts,
        ..._saleProducts,
      ];

      for (final fav in favoriteProducts) {
        _setFavoriteEverywhere(fav.id, true);
      }
    } catch (e) {
      _productsError = _friendlyError(e);
      _newProducts = [];
      _saleProducts = [];
      _products = [];
    } finally {
      _isLoadingProducts = false;
      notifyListeners();
    }
  }

  // ── Load Products theo Category ──────────────────────────────────────────
  Future<void> loadProductsByCategory(
    int categoryId, {
    bool includeChildren = false,
  }) async {
    if (_isLoadingProducts) return;

    _isLoadingProducts = true;
    _productsError = null;
    _products = [];
    notifyListeners();

    try {
      _products = await _api.fetchProductsByCategory(
        categoryId,
        includeChildren: includeChildren,
      );

      for (final fav in favoriteProducts) {
        _setFavoriteEverywhere(fav.id, true);
      }
    } catch (e) {
      _productsError = _friendlyError(e);
      _products = [];
    } finally {
      _isLoadingProducts = false;
      notifyListeners();
    }
  }

  // ── Load Categories Root: Women / Men / Kids ─────────────────────────────
  Future<void> loadRootCategories() async {
    if (_isLoadingCategories || _rootCategories.isNotEmpty) return;

    _isLoadingCategories = true;
    notifyListeners();

    try {
      _rootCategories = await _api.fetchRootCategories();

      if (_rootCategories.isNotEmpty) {
        _categoryChildren =
            await _api.fetchCategoryChildren(_rootCategories.first.id);
      }
    } catch (_) {
      _rootCategories = [];
      _categoryChildren = [];
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  // ── Load Category Children ────────────────────────────────────────────────
  Future<void> loadCategoryChildren(int parentId) async {
    _isLoadingCategories = true;
    notifyListeners();

    try {
      _categoryChildren = await _api.fetchCategoryChildren(parentId);
    } catch (_) {
      _categoryChildren = [];
    } finally {
      _isLoadingCategories = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    await loadRootCategories();
  }

  // ── Load Slideshows ──────────────────────────────────────────────────────
  Future<void> loadSlideshows() async {
    if (_isLoadingSlides || _slideshows.isNotEmpty) return;

    _isLoadingSlides = true;
    notifyListeners();

    try {
      _slideshows = await _api.fetchSlideshows();
    } catch (_) {
      // Dùng hero banner tĩnh nếu lỗi
    } finally {
      _isLoadingSlides = false;
      notifyListeners();
    }
  }

  // ── Refresh All ──────────────────────────────────────────────────────────
  Future<void> refreshAll() async {
    _products = [];
    _newProducts = [];
    _saleProducts = [];
    _rootCategories = [];
    _categoryChildren = [];
    _slideshows = [];

    await Future.wait([
      loadProducts(force: true),
      loadRootCategories(),
      loadSlideshows(),
    ]);
  }

  String _friendlyError(Object e) {
    final msg = e.toString();

    if (msg.contains('SocketException') || msg.contains('Connection refused')) {
      return 'Không kết nối được server. Kiểm tra backend đang chạy và cấu hình IP.';
    }

    if (msg.contains('TimeoutException')) {
      return 'Server phản hồi quá lâu. Vui lòng thử lại.';
    }

    return 'Lỗi: $msg';
  }
}