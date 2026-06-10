import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/models.dart';

/// Cấu hình base URL.
///
/// Chrome/Web       → localhost:8080
/// Android Emulator → 10.0.2.2:8080
/// Điện thoại thật  → IP máy tính trong LAN
class ApiConfig {
  // Điện thoại thật
  static const String _host = '172.20.10.2';

  static const int _port = 8080;

  static String get baseUrl => 'http://$_host:$_port/api';
}

// ─────────────────────────────────────────────────────────────────────────────
//  ApiService – tập trung toàn bộ HTTP call
// ─────────────────────────────────────────────────────────────────────────────

class ApiService {
  ApiService._();
  static final ApiService instance = ApiService._();

  final _client = http.Client();

  Map<String, String> get _headers => {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      };

  Uri _uri(String path) => Uri.parse('${ApiConfig.baseUrl}$path');

  Future<T> _get<T>(String path, T Function(dynamic json) parser) async {
    final res = await _client
        .get(_uri(path), headers: _headers)
        .timeout(const Duration(seconds: 15));

    if (res.statusCode == 200) {
      final decoded = jsonDecode(utf8.decode(res.bodyBytes));
      return parser(decoded);
    }

    throw ApiException(
      res.statusCode,
      'GET $path thất bại: ${res.body}',
    );
  }

  // ── Products ─────────────────────────────────────────────────────────────

  Future<Map<String, dynamic>> fetchHome() =>
      _get<Map<String, dynamic>>(
        '/home',
        (json) => json as Map<String, dynamic>,
      );

  Future<List<Product>> fetchProducts() =>
      _get<List<Product>>(
        '/home',
        (json) {
          final saleProducts = (json['saleProducts'] as List<dynamic>? ?? [])
              .map((e) => Product.fromJson(e))
              .toList();

          final newProducts = (json['newProducts'] as List<dynamic>? ?? [])
              .map((e) => Product.fromJson(e))
              .toList();

          return [
            ...saleProducts,
            ...newProducts,
          ];
        },
      );

  Future<List<Product>> fetchProductsByCategory(
    int categoryId, {
    bool includeChildren = false,
  }) {
    final path =
        '/products/category/$categoryId?includeChildren=$includeChildren';

    return _get<List<Product>>(
      path,
      (json) => (json as List)
          .map((e) => Product.fromJson(e))
          .toList(),
    );
  }

  Future<Product> fetchProductById(int id) =>
      _get<Product>(
        '/products/$id/dto',
        (json) => Product.fromJson(json),
      );

  // ── Categories ───────────────────────────────────────────────────────────

  Future<List<ApiCategory>> fetchRootCategories() =>
      _get<List<ApiCategory>>(
        '/categories/root',
        (json) => (json as List)
            .map((e) => ApiCategory.fromJson(e))
            .toList(),
      );

  Future<List<ApiCategory>> fetchCategoryChildren(int parentId) =>
      _get<List<ApiCategory>>(
        '/categories/$parentId/children',
        (json) => (json as List)
            .map((e) => ApiCategory.fromJson(e))
            .toList(),
      );

  // ── Slideshows ───────────────────────────────────────────────────────────

  Future<List<ApiSlideshow>> fetchSlideshows() =>
      _get<List<ApiSlideshow>>(
        '/slideshows/published',
        (json) =>
            (json as List).map((e) => ApiSlideshow.fromJson(e)).toList(),
      );
}

// ─────────────────────────────────────────────────────────────────────────────
//  Exception
// ─────────────────────────────────────────────────────────────────────────────

class ApiException implements Exception {
  final int statusCode;
  final String message;

  ApiException(this.statusCode, this.message);

  @override
  String toString() => 'ApiException($statusCode): $message';
}