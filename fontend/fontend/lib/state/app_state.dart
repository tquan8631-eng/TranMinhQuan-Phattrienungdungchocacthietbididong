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

  // Giữ lại getter này để các màn cũ đang dùng state.categories không lỗi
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

  double get cartTotal =>
      cartItems.fold(0, (sum, item) => sum + item.product.price * item.quantity);

  int get cartCount => cartItems.fold(0, (sum, item) => sum + item.quantity);

  // ── Favorites ────────────────────────────────────────────────────────────
  List<Product> favoriteProducts = [];

  void toggleFavorite(Product product) {
    if (favoriteProducts.any((p) => p.id == product.id)) {
      favoriteProducts.removeWhere((p) => p.id == product.id);
      product.isFavorite = false;
    } else {
      favoriteProducts.add(product);
      product.isFavorite = true;
    }

    notifyListeners();
  }

  bool isFavorite(Product product) =>
      favoriteProducts.any((p) => p.id == product.id);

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

  // Giữ lại hàm cũ để HomeScreen hoặc file cũ gọi không lỗi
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