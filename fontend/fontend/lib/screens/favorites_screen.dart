import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../state/app_state.dart';
import '../widgets/common_widgets.dart';
import '../screens/product_detail_screen.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  bool _isGrid = false;
  int _selectedTag = 0;

  final _tags = ['Summer', 'T-Shirts', 'Shirts'];

  Widget _favoriteImage(String? imageUrl, double width, double height) {
    if (imageUrl == null || imageUrl.isEmpty) {
      return Container(
        width: width,
        height: height,
        color: AppTheme.grey,
        child: const Icon(Icons.image, color: AppTheme.greyText),
      );
    }

    if (imageUrl.startsWith('http')) {
      return Image.network(
        imageUrl,
        width: width,
        height: height,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: width,
            height: height,
            color: AppTheme.grey,
            child: const Icon(Icons.image, color: AppTheme.greyText),
          );
        },
      );
    }

    return Image.asset(
      'assets/images/$imageUrl',
      width: width,
      height: height,
      fit: BoxFit.cover,
      errorBuilder: (_, __, ___) {
        return Container(
          width: width,
          height: height,
          color: AppTheme.grey,
          child: const Icon(Icons.image, color: AppTheme.greyText),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<AppState>(
      builder: (context, state, _) {
        final favs = state.favoriteProducts;

        return Scaffold(
          body: SafeArea(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Favorites',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.search),
                        onPressed: () {},
                      ),
                    ],
                  ),
                ),
                SizedBox(
                  height: 48,
                  child: ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    scrollDirection: Axis.horizontal,
                    itemCount: _tags.length,
                    itemBuilder: (context, i) {
                      final selected = i == _selectedTag;

                      return GestureDetector(
                        onTap: () => setState(() => _selectedTag = i),
                        child: Container(
                          margin: const EdgeInsets.only(
                            right: 8,
                            top: 8,
                            bottom: 8,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          decoration: BoxDecoration(
                            color: selected ? AppTheme.black : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: selected
                                  ? AppTheme.black
                                  : AppTheme.greyBorder,
                            ),
                          ),
                          child: Center(
                            child: Text(
                              _tags[i],
                              style: TextStyle(
                                color: selected ? Colors.white : AppTheme.black,
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4,
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.tune, size: 18),
                      const SizedBox(width: 4),
                      const Text(
                        'Filters',
                        style: TextStyle(fontSize: 13),
                      ),
                      const SizedBox(width: 16),
                      const Icon(Icons.sort, size: 18),
                      const SizedBox(width: 4),
                      const Text(
                        'Price: lowest to high',
                        style: TextStyle(fontSize: 13),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: () => setState(() => _isGrid = !_isGrid),
                        child: Icon(
                          _isGrid ? Icons.view_list : Icons.grid_view,
                          size: 20,
                        ),
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),
                Expanded(
                  child: favs.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.favorite_border,
                                size: 80,
                                color: AppTheme.greyBorder,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No favorites yet',
                                style: TextStyle(color: AppTheme.greyText),
                              ),
                            ],
                          ),
                        )
                      : _isGrid
                          ? GridView.builder(
                              padding: const EdgeInsets.all(16),
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                childAspectRatio: 0.6,
                                crossAxisSpacing: 12,
                                mainAxisSpacing: 12,
                              ),
                              itemCount: favs.length,
                              itemBuilder: (context, i) {
                                return ProductCard(
                                  product: favs[i],
                                  isGrid: true,
                                );
                              },
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.all(16),
                              itemCount: favs.length,
                              itemBuilder: (context, i) {
                                final p = favs[i];

                                return GestureDetector(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ProductDetailScreen(
                                          product: p,
                                        ),
                                      ),
                                    );
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 12),
                                    padding: const EdgeInsets.only(right: 8),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Row(
                                      children: [
                                        ClipRRect(
                                          borderRadius: const BorderRadius.only(
                                            topLeft: Radius.circular(8),
                                            bottomLeft: Radius.circular(8),
                                          ),
                                          child: _favoriteImage(
                                            p.imageUrl,
                                            80,
                                            104,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                p.brand,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  color: AppTheme.greyText,
                                                  fontSize: 11,
                                                ),
                                              ),
                                              Text(
                                                p.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 16,
                                                ),
                                              ),
                                              Text(
                                                'Color: ${p.colors.first}, Size: L',
                                                style: const TextStyle(
                                                  color: AppTheme.greyText,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              StarRating(
                                                rating: p.rating,
                                                reviewCount: p.reviewCount,
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '\$${p.price}',
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.w700,
                                                  fontSize: 16,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Column(
                                          children: [
                                            GestureDetector(
                                              onTap: () {
                                                state.toggleFavorite(p);
                                              },
                                              child: const Icon(
                                                Icons.close,
                                                size: 18,
                                                color: AppTheme.greyText,
                                              ),
                                            ),
                                            const SizedBox(height: 24),
                                            GestureDetector(
                                              onTap: () {
                                                state.addToCart(
                                                  p,
                                                  'L',
                                                  p.colors.isNotEmpty
                                                      ? p.colors.first
                                                      : 'Black',
                                                );

                                                ScaffoldMessenger.of(context)
                                                    .showSnackBar(
                                                  SnackBar(
                                                    content: Text(
                                                      '${p.name} added to bag',
                                                    ),
                                                    backgroundColor:
                                                        AppTheme.primary,
                                                  ),
                                                );
                                              },
                                              child: Container(
                                                width: 36,
                                                height: 36,
                                                decoration: const BoxDecoration(
                                                  color: AppTheme.primary,
                                                  shape: BoxShape.circle,
                                                ),
                                                child: const Icon(
                                                  Icons.shopping_cart_outlined,
                                                  size: 18,
                                                  color: Colors.white,
                                                ),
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
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}