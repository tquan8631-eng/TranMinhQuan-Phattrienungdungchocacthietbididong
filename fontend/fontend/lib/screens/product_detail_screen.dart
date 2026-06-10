import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../models/models.dart';
import '../widgets/common_widgets.dart';
import '../state/app_state.dart';
import '../services/api_service.dart';
import 'reviews_screen.dart';

class ProductDetailScreen extends StatefulWidget {
  final Product product;

  const ProductDetailScreen({
    super.key,
    required this.product,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  String? _selectedSize;
  String _selectedColor = 'Black';
  int _currentImageIndex = 0;

  final PageController _pageCtrl = PageController();

  Product? _fullProduct;
  bool _loadingDetail = false;

  @override
  void initState() {
    super.initState();
    _loadFullDetail();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AppState>().loadProducts();
    });
  }

  @override
  void dispose() {
    _pageCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadFullDetail() async {
    if (widget.product.galleryImages.isNotEmpty) return;

    setState(() => _loadingDetail = true);

    try {
      final detail =
          await ApiService.instance.fetchProductById(widget.product.id);

      if (mounted) {
        setState(() => _fullProduct = detail);
      }
    } catch (_) {
      // Nếu lỗi thì dùng product ban đầu.
    } finally {
      if (mounted) {
        setState(() => _loadingDetail = false);
      }
    }
  }

  Product get _product => _fullProduct ?? widget.product;

  List<String> get _images {
    if (_product.galleryImages.isNotEmpty) {
      return _product.galleryImages;
    }

    if (_product.imageUrl != null && _product.imageUrl!.isNotEmpty) {
      return [_product.imageUrl!];
    }

    return [];
  }

  @override
  Widget build(BuildContext context) {
    final state = context.read<AppState>();

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 420,
            pinned: true,
            backgroundColor: Colors.white,
            elevation: 0.5,
            leading: IconButton(
              icon: const Icon(
                Icons.arrow_back_ios,
                size: 20,
                color: AppTheme.black,
              ),
              onPressed: () => Navigator.pop(context),
            ),
            actions: [
              IconButton(
                icon: const Icon(
                  Icons.share_outlined,
                  color: AppTheme.black,
                ),
                onPressed: () {},
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: _buildGallery(),
            ),
          ),

          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildSelectors(state),

                  const SizedBox(height: 14),

                  _buildProductTitleAndPrice(),

                  const SizedBox(height: 8),

                  _buildStockInfo(),

                  const SizedBox(height: 16),

                  _buildDescription(),

                  const SizedBox(height: 24),

                  RedButton(
                    text: 'ADD TO CART',
                    onPressed: _product.quantity > 0
                        ? () {
                            if (_selectedSize == null) {
                              _showSizeSheet(context);
                              return;
                            }

                            state.addToCart(
                              _product,
                              _selectedSize!,
                              _selectedColor,
                            );

                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  '${_product.name} added to cart',
                                ),
                                backgroundColor: AppTheme.primary,
                                behavior: SnackBarBehavior.floating,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          }
                        : null,
                  ),

                  const SizedBox(height: 22),

                  _InfoRow(
                    title: 'Shipping info',
                    onTap: () {},
                  ),

                  _InfoRow(
                    title: 'Support',
                    onTap: () {},
                  ),

                  const SizedBox(height: 24),

                  _buildRelatedProducts(),

                  const SizedBox(height: 32),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectors(AppState state) {
    return Row(
      children: [
        GestureDetector(
          onTap: () => _showSizeSheet(context),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 8,
            ),
            decoration: BoxDecoration(
              border: Border.all(color: AppTheme.greyBorder),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _selectedSize ?? 'Select size',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.keyboard_arrow_down, size: 16),
              ],
            ),
          ),
        ),

        const SizedBox(width: 8),

        DropdownButton<String>(
          value: _selectedColor,
          items: _product.colors
              .map(
                (c) => DropdownMenuItem(
                  value: c,
                  child: Text(c),
                ),
              )
              .toList(),
          onChanged: (v) => setState(() => _selectedColor = v!),
          underline: const SizedBox(),
          style: const TextStyle(
            color: AppTheme.black,
            fontSize: 13,
          ),
          icon: const Icon(Icons.keyboard_arrow_down, size: 18),
        ),

        const Spacer(),

        AnimatedBuilder(
          animation: state,
          builder: (_, __) {
            final fav = state.isFavorite(_product);

            return GestureDetector(
              onTap: () => state.toggleFavorite(_product),
              child: Icon(
                fav ? Icons.favorite : Icons.favorite_border,
                color: fav ? AppTheme.primary : AppTheme.greyText,
                size: 28,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildProductTitleAndPrice() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _product.name,
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  height: 1.2,
                ),
              ),

              if (_product.brand.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    _product.brand,
                    style: const TextStyle(
                      color: AppTheme.greyText,
                      fontSize: 13,
                    ),
                  ),
                ),

              const SizedBox(height: 6),

              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const ReviewsScreen(),
                  ),
                ),
                child: Row(
                  children: [
                    StarRating(
                      rating: _product.rating,
                      reviewCount: _product.reviewCount,
                    ),
                    const SizedBox(width: 4),
                    const Icon(
                      Icons.chevron_right,
                      size: 16,
                      color: AppTheme.greyText,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),

        const SizedBox(width: 12),

        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              '\$${_product.price.toStringAsFixed(_product.price % 1 == 0 ? 0 : 2)}',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.w900,
              ),
            ),

            if (_product.originalPrice != null &&
                _product.originalPrice! > _product.price)
              Text(
                '\$${_product.originalPrice!.toStringAsFixed(0)}',
                style: const TextStyle(
                  decoration: TextDecoration.lineThrough,
                  color: AppTheme.greyText,
                  fontSize: 14,
                ),
              ),

            if (_product.discountPercent != null)
              Container(
                margin: const EdgeInsets.only(top: 4),
                padding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: AppTheme.primary,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '-${_product.discountPercent}%',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _buildStockInfo() {
    final inStock = _product.quantity > 0;

    return Row(
      children: [
        Icon(
          inStock ? Icons.check_circle_outline : Icons.remove_circle_outline,
          size: 16,
          color: inStock ? Colors.green : Colors.red,
        ),
        const SizedBox(width: 4),
        Text(
          inStock ? '${_product.quantity} sản phẩm còn lại' : 'Hết hàng',
          style: TextStyle(
            fontSize: 13,
            color: inStock ? Colors.green : Colors.red,
            fontWeight: FontWeight.w600,
          ),
        ),

        if (_product.sku != null && _product.sku!.isNotEmpty) ...[
          const SizedBox(width: 12),
          Text(
            'SKU: ${_product.sku}',
            style: const TextStyle(
              color: AppTheme.greyText,
              fontSize: 12,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDescription() {
    final description =
        _product.productDescription != null &&
                _product.productDescription!.isNotEmpty
            ? _product.productDescription!
            : 'Short dress in soft cotton jersey with decorative buttons '
                'down the front and a wide, frill-trimmed neckline with '
                'concealed elastication.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Description',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          description,
          style: const TextStyle(
            color: AppTheme.greyText,
            height: 1.6,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildGallery() {
    final images = _images;

    if (_loadingDetail && images.isEmpty) {
      return Container(
        color: Colors.grey.shade200,
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (images.isEmpty) {
      return Container(
        color: AppTheme.grey,
        child: const Center(
          child: Icon(
            Icons.image_outlined,
            size: 60,
            color: Colors.white54,
          ),
        ),
      );
    }

    return Stack(
      children: [
        PageView.builder(
          controller: _pageCtrl,
          itemCount: images.length,
          onPageChanged: (i) => setState(() => _currentImageIndex = i),
          itemBuilder: (_, i) => SizedBox.expand(
            child: _buildProductImage(images[i]),
          ),
        ),

        if (images.length > 1)
          Positioned(
            bottom: 12,
            left: 0,
            right: 0,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(images.length, (i) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: _currentImageIndex == i ? 16 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: _currentImageIndex == i
                        ? Colors.white
                        : Colors.white54,
                    borderRadius: BorderRadius.circular(3),
                  ),
                );
              }),
            ),
          ),
      ],
    );
  }

  Widget _buildProductImage(String image) {
    if (image.startsWith('http://') || image.startsWith('https://')) {
      return CachedNetworkImage(
        imageUrl: image,
        fit: BoxFit.cover,
        errorWidget: (_, __, ___) => Container(color: AppTheme.grey),
      );
    }

    return Image.asset(
      'assets/images/$image',
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) => Container(color: AppTheme.grey),
    );
  }

  Widget _buildRelatedProducts() {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final relatedProducts = state.products
            .where((p) => p.id != _product.id)
            .take(10)
            .toList();

        if (relatedProducts.isEmpty) {
          return const SizedBox.shrink();
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'You can also like this',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                Text(
                  '${relatedProducts.length} items',
                  style: const TextStyle(
                    color: AppTheme.greyText,
                    fontSize: 11,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            SizedBox(
              height: 270,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: relatedProducts.length,
                itemBuilder: (context, index) {
                  final item = relatedProducts[index];

                  return Container(
                    width: 150,
                    margin: const EdgeInsets.only(right: 12),
                    child: ProductCard(
                      product: item,
                      isGrid: true,
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSizeSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Select Size',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),

            const SizedBox(height: 16),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              children: _product.sizes.map((size) {
                final selected = _selectedSize == size;

                return GestureDetector(
                  onTap: () {
                    setState(() => _selectedSize = size);
                    Navigator.pop(context);
                  },
                  child: Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: selected ? AppTheme.black : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: selected
                            ? AppTheme.black
                            : AppTheme.greyBorder,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        size,
                        style: TextStyle(
                          color: selected ? Colors.white : AppTheme.black,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String title;
  final VoidCallback onTap;

  const _InfoRow({
    required this.title,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(height: 1),
        ListTile(
          dense: true,
          contentPadding: EdgeInsets.zero,
          title: Text(
            title,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: const Icon(
            Icons.chevron_right,
            size: 20,
          ),
          onTap: onTap,
        ),
      ],
    );
  }
}