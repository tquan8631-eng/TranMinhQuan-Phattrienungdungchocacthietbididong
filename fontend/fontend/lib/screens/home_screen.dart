import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:shimmer/shimmer.dart';

import '../theme/app_theme.dart';
import '../models/models.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import 'shop_screen.dart';
import 'visual_search_screen.dart';
import 'product_detail_screen.dart';
import 'dart:async';

// ─────────────────────────────────────────────────────────────────────────────
//  HomeScreen — swipeable 3-page PageView với dữ liệu từ Spring Boot API
// ─────────────────────────────────────────────────────────────────────────────
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _pageController = PageController();
  int _currentPage = 0;

  @override
  void initState() {
    super.initState();
    // Tải data từ API khi màn hình khởi động
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AppState>();
      state.loadProducts();
      state.loadRootCategories();
      state.loadSlideshows();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onPageChanged(int index) => setState(() => _currentPage = index);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Stack(
        children: [
          // ── PageView ─────────────────────────────────────────────────────
          PageView(
            controller: _pageController,
            onPageChanged: _onPageChanged,
            children: const [
              _Page1(), // Main page – New + Sale + All Products
              _Page2(), // Street clothes / Sale
              _Page3(), // Category tiles
            ],
          ),

          // ── Dot indicator ──────────────────────────────────────────────
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) {
                final active = i == _currentPage;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: active ? AppTheme.primary : Colors.grey.shade400,
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
          ),

          // ── Camera FAB ─────────────────────────────────────────────────
          SafeArea(
            child: Align(
              alignment: Alignment.topRight,
              child: Padding(
                padding: const EdgeInsets.only(top: 8, right: 8),
                child: FloatingActionButton.small(
                  heroTag: 'vsearch',
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VisualSearchScreen(),
                    ),
                  ),
                  backgroundColor: Colors.white.withOpacity(0.9),
                  elevation: 2,
                  child: const Icon(
                    Icons.camera_alt_outlined,
                    color: AppTheme.black,
                    size: 20,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Page 1 — Main page với dữ liệu API thực
// ─────────────────────────────────────────────────────────────────────────────
class _Page1 extends StatelessWidget {
  const _Page1();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return RefreshIndicator(
          color: AppTheme.primary,
          onRefresh: () => state.refreshAll(),
          child: CustomScrollView(
            slivers: [
              // ── Hero banner (slideshow từ API hoặc tĩnh) ────────────────
              SliverToBoxAdapter(child: _HeroBanner(state: state)),

              // ── Tiêu đề "New" ────────────────────────────────────────────
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: 'New',
                  subtitle: "You've never seen it before!",
                  onViewAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ShopScreen()),
                  ),
                ),
              ),

              // ── New products – horizontal scroll ─────────────────────────
              SliverToBoxAdapter(child: _HorizontalNewProducts(state: state)),

              // ── Tiêu đề "Sale" ───────────────────────────────────────────
              SliverToBoxAdapter(
                child: _SectionHeader(
                  title: 'Sale',
                  subtitle: 'Super summer sale',
                  onViewAll: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ShopScreen()),
                  ),
                ),
              ),

              // ── Sale products – horizontal scroll ────────────────────────
              SliverToBoxAdapter(child: _HorizontalSaleProducts(state: state)),

              // ── Collection grid thay cho All Products ───────────────────
              const SliverToBoxAdapter(
                child: _CollectionGrid(),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 80),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _DetailedProductCard – card sản phẩm chi tiết đầy đủ
// ─────────────────────────────────────────────────────────────────────────────
class _DetailedProductCard extends StatelessWidget {
  final Product product;
  final AppState state;

  const _DetailedProductCard({required this.product, required this.state});

  @override
  Widget build(BuildContext context) {
    final hasDiscount =
        product.discountPercent != null && product.discountPercent! > 0;
    final outOfStock = product.quantity == 0;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ProductDetailScreen(product: product),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.07),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Ảnh sản phẩm ──────────────────────────────────────────────
            Expanded(
              flex: 5,
              child: Stack(
                children: [
                  // Ảnh
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(12),
                    ),
                    child:
                        product.imageUrl != null && product.imageUrl!.isNotEmpty
                        ? Image.asset(
                            "assets/images/${product.imageUrl!}",
                            width: double.infinity,
                            height: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) =>
                                _PlaceholderImage(name: product.name),
                          )
                        : _PlaceholderImage(name: product.name),
                  ),

                  // Badge giảm giá
                  if (hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _Badge(
                        label: '-${product.discountPercent}%',
                        color: AppTheme.primary,
                      ),
                    ),

                  // Badge hết hàng
                  if (outOfStock)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _Badge(
                        label: 'Hết hàng',
                        color: Colors.grey.shade600,
                      ),
                    ),

                  // Badge NEW (mới tạo trong 30 ngày)
                  if (!outOfStock && !hasDiscount)
                    Positioned(
                      top: 8,
                      left: 8,
                      child: _Badge(label: 'NEW', color: AppTheme.black),
                    ),

                  // Nút yêu thích
                  Positioned(
                    bottom: 8,
                    right: 8,
                    child: AnimatedBuilder(
                      animation: state,
                      builder: (_, __) {
                        final fav = state.isFavorite(product);
                        return GestureDetector(
                          onTap: () => state.toggleFavorite(product),
                          child: Container(
                            width: 32,
                            height: 32,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              fav ? Icons.favorite : Icons.favorite_border,
                              size: 16,
                              color: fav ? AppTheme.primary : AppTheme.greyText,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // ── Info sản phẩm ──────────────────────────────────────────────
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 8,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Tên sản phẩm
                    Text(
                      product.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13,
                        height: 1.3,
                      ),
                    ),

                    // Brand / mô tả ngắn
                    if (product.brand.isNotEmpty)
                      Text(
                        product.brand,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.grey.shade500,
                          fontSize: 11,
                        ),
                      ),

                    // SKU (nếu có)
                    if (product.sku != null && product.sku!.isNotEmpty)
                      Text(
                        'SKU: ${product.sku}',
                        style: TextStyle(
                          color: Colors.grey.shade400,
                          fontSize: 10,
                        ),
                      ),

                    // Giá
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        // Giá hiện tại
                        Text(
                          '\$${product.price.toStringAsFixed(product.price % 1 == 0 ? 0 : 2)}',
                          style: const TextStyle(
                            color: AppTheme.primary,
                            fontWeight: FontWeight.w800,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(width: 4),
                        // Giá gốc (gạch)
                        if (product.originalPrice != null &&
                            product.originalPrice! > product.price)
                          Text(
                            '\$${product.originalPrice!.toStringAsFixed(0)}',
                            style: const TextStyle(
                              decoration: TextDecoration.lineThrough,
                              color: AppTheme.greyText,
                              fontSize: 11,
                            ),
                          ),
                      ],
                    ),

                    // Số lượng tồn kho
                    Row(
                      children: [
                        Icon(
                          outOfStock
                              ? Icons.remove_circle_outline
                              : Icons.check_circle_outline,
                          size: 11,
                          color: outOfStock ? Colors.red : Colors.green,
                        ),
                        const SizedBox(width: 3),
                        Text(
                          outOfStock
                              ? 'Hết hàng'
                              : '${product.quantity} còn lại',
                          style: TextStyle(
                            fontSize: 10,
                            color: outOfStock ? Colors.red : Colors.green,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Skeleton loading card
// ─────────────────────────────────────────────────────────────────────────────
class _ProductCardSkeleton extends StatelessWidget {
  const _ProductCardSkeleton();

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey.shade300,
      highlightColor: Colors.grey.shade100,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          children: [
            Expanded(
              flex: 5,
              child: Container(
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
                ),
              ),
            ),
            Expanded(
              flex: 3,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    Container(
                      height: 10,
                      color: Colors.white,
                      width: double.infinity,
                    ),
                    Container(height: 10, color: Colors.white, width: 80),
                    Container(height: 12, color: Colors.white, width: 60),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  _HeroBanner – hiện slideshow từ API hoặc ảnh tĩnh
// ─────────────────────────────────────────────────────────────────────────────
class _HeroBanner extends StatefulWidget {
  final AppState state;
  const _HeroBanner({required this.state});

  @override
  State<_HeroBanner> createState() => _HeroBannerState();
}

class _HeroBannerState extends State<_HeroBanner> {
  final _ctrl = PageController();
  int _current = 0;
  Timer? _timer;

  static const _fallback = [
    {
      'image':
          'https://images.unsplash.com/photo-1558618666-fcd25c85cd64?w=800',
      'title': 'Fashion\nsale',
      'btnLabel': 'Check',
    },
    {
      'image':
          'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=800',
      'title': 'Street\nclothes',
      'btnLabel': 'Shop Now',
    },
  ];

  @override
  void initState() {
    super.initState();

    _timer = Timer.periodic(const Duration(seconds: 3), (_) {
      if (!_ctrl.hasClients) return;

      final slides = widget.state.slideshows;
      final count = slides.isEmpty ? _fallback.length : slides.length;

      if (count <= 1) return;

      final nextPage = (_current + 1) % count;

      _ctrl.animateToPage(
        nextPage,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final slides = widget.state.slideshows;
    final count = slides.isEmpty ? _fallback.length : slides.length;

    return SizedBox(
      height: 460,
      child: Stack(
        children: [
          PageView.builder(
            controller: _ctrl,
            onPageChanged: (i) => setState(() => _current = i),
            itemCount: count,
            itemBuilder: (_, i) {
              if (slides.isEmpty) {
                return _BannerSlide(
                  imageUrl: _fallback[i]['image']!,
                  title: _fallback[i]['title']!,
                  btnLabel: _fallback[i]['btnLabel']!,
                );
              }

              final slide = slides[i];

              return _BannerSlide(
                imageUrl: slide.image,
                title: slide.title ?? 'New Collection',
                description: slide.description,
                btnLabel: slide.btnLabel ?? 'Shop Now',
              );
            },
          ),

          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(count, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 250),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _current == i ? 18 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _current == i
                        ? Colors.white
                        : Colors.white.withOpacity(0.5),
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _BannerSlide extends StatelessWidget {
  final String imageUrl;
  final String title;
  final String? description;
  final String btnLabel;

  const _BannerSlide({
    required this.imageUrl,
    required this.title,
    this.description,
    required this.btnLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        CachedNetworkImage(
          imageUrl: imageUrl,
          height: 460,
          width: double.infinity,
          fit: BoxFit.cover,
          placeholder: (_, __) => Container(height: 460, color: AppTheme.grey),
          errorWidget: (_, __, ___) =>
              Container(height: 460, color: AppTheme.grey),
        ),
        Container(
          height: 460,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Colors.transparent, Colors.black.withOpacity(0.65)],
            ),
          ),
        ),
        Positioned(
          bottom: 48,
          left: 20,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 38,
                  fontWeight: FontWeight.w900,
                  height: 1.1,
                ),
              ),
              if (description != null && description!.isNotEmpty) ...[
                const SizedBox(height: 6),
                Text(
                  description!,
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.85),
                    fontSize: 13,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {},
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  minimumSize: const Size(100, 38),
                ),
                child: Text(
                  btnLabel,
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Section Header
// ─────────────────────────────────────────────────────────────────────────────
class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onViewAll;

  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.onViewAll,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 22, 16, 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                subtitle,
                style: const TextStyle(color: AppTheme.greyText, fontSize: 12),
              ),
            ],
          ),
          TextButton(
            onPressed: onViewAll,
            child: const Text(
              'View all',
              style: TextStyle(color: AppTheme.greyText),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Horizontal New Products
// ─────────────────────────────────────────────────────────────────────────────
class _HorizontalNewProducts extends StatelessWidget {
  final AppState state;

  const _HorizontalNewProducts({
    required this.state,
  });

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingProducts && state.products.isEmpty) {
      return _HorizontalSkeleton(height: 265, itemWidth: 160);
    }

    final newProducts = state.newProducts;

    if (newProducts.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 265,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: newProducts.length,
        itemBuilder: (context, i) {
          final product = newProducts[i];

          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            ),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _ProductImage(
                            imageUrl: product.imageUrl,
                            name: product.name,
                            width: 160,
                            height: double.infinity,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _Badge(
                            label: 'NEW',
                            color: AppTheme.black,
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: AnimatedBuilder(
                            animation: state,
                            builder: (_, __) {
                              final fav = state.isFavorite(product);

                              return GestureDetector(
                                onTap: () => state.toggleFavorite(product),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    fav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    size: 16,
                                    color: fav
                                        ? AppTheme.primary
                                        : AppTheme.greyText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  StarRating(
                    rating: product.rating,
                    reviewCount: product.reviewCount,
                  ),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Text(
                    '\$${product.price.toStringAsFixed(0)}',
                    style: const TextStyle(
                      color: AppTheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Horizontal Sale Products
// ─────────────────────────────────────────────────────────────────────────────
class _HorizontalSaleProducts extends StatelessWidget {
  final AppState state;
  const _HorizontalSaleProducts({required this.state});

  @override
  Widget build(BuildContext context) {
    if (state.isLoadingProducts && state.products.isEmpty) {
      return _HorizontalSkeleton(height: 265, itemWidth: 160);
    }
    final saleProducts = state.saleProducts;
    if (saleProducts.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Text(
          'Chưa có sản phẩm sale.',
          style: TextStyle(color: Colors.grey.shade400, fontSize: 13),
        ),
      );
    }

    return SizedBox(
      height: 265,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: saleProducts.length,
        itemBuilder: (context, i) {
          final product = saleProducts[i];
          return GestureDetector(
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ProductDetailScreen(product: product),
              ),
            ),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: _ProductImage(
                            imageUrl: product.imageUrl,
                            name: product.name,
                            width: 160,
                            height: double.infinity,
                          ),
                        ),
                        Positioned(
                          top: 8,
                          left: 8,
                          child: _Badge(
                            label: '-${product.discountPercent}%',
                            color: AppTheme.primary,
                          ),
                        ),
                        Positioned(
                          bottom: 8,
                          right: 8,
                          child: AnimatedBuilder(
                            animation: state,
                            builder: (_, __) {
                              final fav = state.isFavorite(product);
                              return GestureDetector(
                                onTap: () => state.toggleFavorite(product),
                                child: Container(
                                  width: 30,
                                  height: 30,
                                  decoration: const BoxDecoration(
                                    color: Colors.white,
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    fav
                                        ? Icons.favorite
                                        : Icons.favorite_border,
                                    size: 16,
                                    color: fav
                                        ? AppTheme.primary
                                        : AppTheme.greyText,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 6),
                  StarRating(
                    rating: product.rating,
                    reviewCount: product.reviewCount,
                  ),
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  Row(
                    children: [
                      if (product.originalPrice != null)
                        Text(
                          '\$${product.originalPrice!.toStringAsFixed(0)}',
                          style: const TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: AppTheme.greyText,
                            fontSize: 12,
                          ),
                        ),
                      const SizedBox(width: 4),
                      Text(
                        '\$${product.price.toStringAsFixed(0)}',
                        style: const TextStyle(
                          color: AppTheme.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Page 2 — Street clothes
// ─────────────────────────────────────────────────────────────────────────────
class _Page2 extends StatelessWidget {
  const _Page2();

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Stack(
                children: [
                  CachedNetworkImage(
                    imageUrl:
                        'https://images.unsplash.com/photo-1509631179647-0177331693ae?w=800',
                    height: 340,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    errorWidget: (_, __, ___) =>
                        Container(height: 340, color: AppTheme.grey),
                  ),
                  Container(
                    height: 340,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withOpacity(0.55),
                        ],
                      ),
                    ),
                  ),
                  const Positioned(
                    bottom: 24,
                    left: 20,
                    child: Text(
                      'Street clothes',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'Sale',
                subtitle: 'Super summer sale',
                onViewAll: () {},
              ),
            ),
            SliverToBoxAdapter(child: _HorizontalSaleProducts(state: state)),
            const SliverToBoxAdapter(
  child: _CollectionGrid(),
),

const SliverToBoxAdapter(
  child: SizedBox(height: 80),
),
            SliverToBoxAdapter(
              child: _SectionHeader(
                title: 'New Arrivals',
                subtitle: 'Just added to the store',
                onViewAll: () {},
              ),
            ),
            SliverToBoxAdapter(child: _HorizontalNewProducts(state: state)),

            const SliverToBoxAdapter(child: SizedBox(height: 60)),
          ],
        );
      },
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Page 3 — Category tiles từ API
// ─────────────────────────────────────────────────────────────────────────────
class _Page3 extends StatelessWidget {
  const _Page3();

  // Fallback categories nếu API chưa có data
  static const _fallbackCats = [
    'Tops',
    'Shirts & Blouses',
    'Cardigans',
    'Knitwear',
    'Blazers',
    'Outerwear',
    'Pants',
    'Jeans',
    'Shorts',
    'Skirts',
    'Dresses',
    'Accessories',
  ];

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final cats = state.categories;
        final items = cats.isNotEmpty
            ? cats.map((c) => c.categoryName).toList()
            : _fallbackCats;

        return CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: const [
                    Text(
                      'Categories',
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    SizedBox(height: 4),
                    Text(
                      'Browse by category',
                      style: TextStyle(color: AppTheme.greyText, fontSize: 13),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 60),
              sliver: SliverGrid(
                delegate: SliverChildBuilderDelegate((context, i) {
                  final catName = items[i];
                  final catObj = cats.isNotEmpty ? cats[i] : null;
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(builder: (_) => const ShopScreen()),
                    ),
                    child: _CategoryTile(
                      name: catName,
                      imageUrl: catObj?.image,
                    ),
                  );
                }, childCount: items.length),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.4,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CategoryTile extends StatelessWidget {
  final String name;
  final String? imageUrl;

  const _CategoryTile({required this.name, this.imageUrl});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (imageUrl != null && imageUrl!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: imageUrl!,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) =>
                  Container(color: Colors.grey.shade200),
            )
          else
            Container(color: Colors.grey.shade200),

          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Colors.transparent, Colors.black.withOpacity(0.5)],
              ),
            ),
          ),
          Positioned(
            bottom: 12,
            left: 12,
            right: 12,
            child: Text(
              name,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w700,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  Shared helpers
// ─────────────────────────────────────────────────────────────────────────────

/// Badge (discount, NEW, hết hàng)
class _Badge extends StatelessWidget {
  final String label;
  final Color color;

  const _Badge({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}

/// Ảnh sản phẩm với CachedNetworkImage + fallback
class _ProductImage extends StatelessWidget {
  final String? imageUrl;
  final String name;
  final double width;
  final double height;

  const _ProductImage({
    required this.imageUrl,
    required this.name,
    required this.width,
    required this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (imageUrl == null || imageUrl!.isEmpty) {
      return _PlaceholderImage(name: name);
    }

    return Image.asset(
      "assets/images/${imageUrl!}",
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => _PlaceholderImage(name: name),
    );
  }
}

/// Placeholder khi không có ảnh
class _PlaceholderImage extends StatelessWidget {
  final String name;
  const _PlaceholderImage({required this.name});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.grey.shade200,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.image_outlined, color: Colors.grey.shade400, size: 32),
            const SizedBox(height: 4),
            Text(
              name.length > 12 ? '${name.substring(0, 12)}…' : name,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

/// Error banner với nút retry
class _ErrorBanner extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const _ErrorBanner({required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red.shade200),
      ),
      child: Column(
        children: [
          Icon(Icons.wifi_off_outlined, color: Colors.red.shade400, size: 40),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.red.shade700, fontSize: 13),
          ),
          const SizedBox(height: 12),
          ElevatedButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Thử lại'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Horizontal skeleton loader
class _HorizontalSkeleton extends StatelessWidget {
  final double height;
  final double itemWidth;

  const _HorizontalSkeleton({required this.height, required this.itemWidth});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: 4,
        itemBuilder: (_, __) => Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            width: itemWidth,
            margin: const EdgeInsets.only(right: 12, top: 8, bottom: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
      ),
    );
  }
}

class _CollectionGrid extends StatelessWidget {
  const _CollectionGrid();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 24, 16, 20),
      child: Column(
        children: [
          _CollectionTile(
            image: 'assets/images/anh18.png',
            title: 'New collection',
            height: 220,
            titleAlignment: Alignment.bottomRight,
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Container(
                  height: 160,
                  color: Colors.white,
                  padding: const EdgeInsets.all(18),
                  child: const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Summer\nsale',
                      style: TextStyle(
                        color: AppTheme.primary,
                        fontSize: 28,
                        fontWeight: FontWeight.w900,
                        height: 1.05,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: _CollectionTile(
                  image: 'assets/images/a7.jpg',
                  title: "Men's\nhoodies",
                  height: 160,
                  titleAlignment: Alignment.bottomLeft,
                ),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: _CollectionTile(
                  image: 'assets/images/a4.jpg',
                  title: 'Black',
                  height: 160,
                  titleAlignment: Alignment.bottomLeft,
                ),
              ),
              const SizedBox(width: 2),
              Expanded(
                child: _CollectionTile(
                  image: 'assets/images/a5.jpg',
                  title: '',
                  height: 160,
                  titleAlignment: Alignment.bottomLeft,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CollectionTile extends StatelessWidget {
  final String image;
  final String title;
  final double height;
  final Alignment titleAlignment;

  const _CollectionTile({
    required this.image,
    required this.title,
    required this.height,
    required this.titleAlignment,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(
            image,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [
                  Colors.black.withOpacity(0.55),
                  Colors.transparent,
                ],
              ),
            ),
          ),
          if (title.isNotEmpty)
            Align(
              alignment: titleAlignment,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  title,
                  textAlign: titleAlignment == Alignment.bottomRight
                      ? TextAlign.right
                      : TextAlign.left,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 27,
                    fontWeight: FontWeight.w900,
                    height: 1.05,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
