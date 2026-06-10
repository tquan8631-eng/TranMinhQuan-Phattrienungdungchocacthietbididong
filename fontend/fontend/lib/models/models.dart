// ─────────────────────────────────────────────────────────────────────────────
//  models.dart – Flutter models tích hợp Spring Boot API
//
//  Database PostgreSQL:
//    id BIGSERIAL / Java Long → Flutter int
//
//  Mapping backend → Flutter:
//    id                         → id
//    productName                 → name
//    salePrice                   → price
//    comparePrice                → originalPrice
//    image / imageUrl / thumbnailUrl → imageUrl
//    discountPercent             → discountPercent
//    shortDescription            → brand
// ─────────────────────────────────────────────────────────────────────────────

class Product {
  final int id;
  final String name;
  final String brand;
  final double price;
  final double? originalPrice;
  final double rating;
  final int reviewCount;
  final String? imageUrl;
  final List<String> galleryImages;
  final bool isNew;
  final int? discountPercent;
  final List<String> sizes;
  final List<String> colors;
  final int quantity;
  final bool published;
  final String? slug;
  final String? productDescription;
  final String? sku;
  bool isFavorite;

  Product({
    required this.id,
    required this.name,
    this.brand = '',
    required this.price,
    this.originalPrice,
    this.rating = 0,
    this.reviewCount = 0,
    this.imageUrl,
    this.galleryImages = const [],
    this.isNew = false,
    this.discountPercent,
    this.sizes = const ['XS', 'S', 'M', 'L', 'XL'],
    this.colors = const ['Black', 'White', 'Red'],
    this.quantity = 0,
    this.published = true,
    this.slug,
    this.productDescription,
    this.sku,
    this.isFavorite = false,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    final salePrice = _toDouble(json['salePrice']);
    final comparePrice = _toNullableDouble(json['comparePrice']);

    int? discount = _toNullableInt(json['discountPercent']);

    if (discount == null &&
        comparePrice != null &&
        comparePrice > salePrice &&
        comparePrice > 0) {
      discount = ((comparePrice - salePrice) / comparePrice * 100).round();
    }

    final gallery = (json['galleryImages'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return Product(
      id: _toInt(json['id']),
      name: json['productName']?.toString() ??
          json['name']?.toString() ??
          '',
      brand: json['shortDescription']?.toString() ??
          json['brand']?.toString() ??
          '',
      price: salePrice,
      originalPrice: comparePrice,
      imageUrl: json['imageUrl']?.toString() ??
          json['image']?.toString() ??
          json['thumbnailUrl']?.toString(),
      galleryImages: gallery,
      isNew: (json['isNew'] as bool?) ?? false,
      discountPercent: discount,
      quantity: _toInt(json['quantity']),
      published: (json['published'] as bool?) ?? true,
      slug: json['slug']?.toString(),
      productDescription: json['productDescription']?.toString() ??
          json['description']?.toString(),
      sku: json['sku']?.toString(),
      rating: _toDouble(json['rating']),
      reviewCount: _toInt(json['reviewCount']),
      isFavorite: (json['isFavorite'] as bool?) ?? false,
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static int? _toNullableInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }

  static double _toDouble(dynamic v) {
    if (v == null) return 0.0;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString()) ?? 0.0;
  }

  static double? _toNullableDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ApiCategory – mapping CategoryDTO
// ─────────────────────────────────────────────────────────────────────────────

class ApiCategory {
  final int id;
  final int? parentId;
  final String categoryName;
  final String? categoryDescription;
  final String? image;
  final String? icon;
  final String? placeholder;
  final bool active;

  ApiCategory({
    required this.id,
    this.parentId,
    required this.categoryName,
    this.categoryDescription,
    this.image,
    this.icon,
    this.placeholder,
    this.active = true,
  });

  factory ApiCategory.fromJson(Map<String, dynamic> json) {
    return ApiCategory(
      id: _toInt(json['id']),
      parentId: _toNullableInt(json['parentId'] ?? json['parent_id']),
      categoryName: json['categoryName']?.toString() ??
          json['category_name']?.toString() ??
          '',
      categoryDescription: json['categoryDescription']?.toString() ??
          json['category_description']?.toString(),
      image: json['image']?.toString(),
      icon: json['icon']?.toString(),
      placeholder: json['placeholder']?.toString(),
      active: (json['active'] as bool?) ?? true,
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }

  static int? _toNullableInt(dynamic v) {
    if (v == null) return null;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString());
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  ApiSlideshow – mapping SlideshowDTO
// ─────────────────────────────────────────────────────────────────────────────

class ApiSlideshow {
  final int id;
  final String? title;
  final String image;
  final String? description;
  final String? btnLabel;
  final String? destinationUrl;
  final int displayOrder;

  ApiSlideshow({
    required this.id,
    this.title,
    required this.image,
    this.description,
    this.btnLabel,
    this.destinationUrl,
    required this.displayOrder,
  });

  factory ApiSlideshow.fromJson(Map<String, dynamic> json) {
    return ApiSlideshow(
      id: _toInt(json['id']),
      title: json['title']?.toString(),
      image: json['image']?.toString() ?? '',
      description: json['description']?.toString(),
      btnLabel: json['btnLabel']?.toString() ??
          json['btn_label']?.toString(),
      destinationUrl: json['destinationUrl']?.toString() ??
          json['destination_url']?.toString(),
      displayOrder: _toInt(json['displayOrder'] ?? json['display_order']),
    );
  }

  static int _toInt(dynamic v) {
    if (v == null) return 0;
    if (v is int) return v;
    if (v is num) return v.toInt();
    return int.tryParse(v.toString()) ?? 0;
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  CartItem
// ─────────────────────────────────────────────────────────────────────────────

class CartItem {
  final Product product;
  int quantity;
  String selectedSize;
  String selectedColor;

  CartItem({
    required this.product,
    this.quantity = 1,
    required this.selectedSize,
    required this.selectedColor,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Order
// ─────────────────────────────────────────────────────────────────────────────

class Order {
  final String orderNumber;
  final String date;
  final String trackingNumber;
  final int quantity;
  final double totalAmount;
  final String status;
  final List<CartItem> items;

  Order({
    required this.orderNumber,
    required this.date,
    required this.trackingNumber,
    required this.quantity,
    required this.totalAmount,
    required this.status,
    required this.items,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  Review
// ─────────────────────────────────────────────────────────────────────────────

class Review {
  final String userName;
  final double rating;
  final String date;
  final String comment;
  final List<String>? photos;

  Review({
    required this.userName,
    required this.rating,
    required this.date,
    required this.comment,
    this.photos,
  });
}

// ─────────────────────────────────────────────────────────────────────────────
//  HomeResponse
// ─────────────────────────────────────────────────────────────────────────────

class HomeResponse {
  final List<Product> newProducts;
  final List<Product> saleProducts;

  HomeResponse({
    required this.newProducts,
    required this.saleProducts,
  });

  factory HomeResponse.fromJson(Map<String, dynamic> json) {
    return HomeResponse(
      newProducts: (json["newProducts"] as List? ?? [])
          .map((e) => Product.fromJson(e))
          .toList(),
      saleProducts: (json["saleProducts"] as List? ?? [])
          .map((e) => Product.fromJson(e))
          .toList(),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
//  AppData – dữ liệu mẫu
// ─────────────────────────────────────────────────────────────────────────────

class AppData {
  static List<Review> reviews = [
    Review(
      userName: 'Helene Moore',
      rating: 4,
      date: 'June 5, 2019',
      comment:
          'The dress is great! Very classy and comfortable. It fit perfectly!',
    ),
    Review(
      userName: 'Kim Shine',
      rating: 2,
      date: 'August 13, 2019',
      comment: 'I loved this dress so much as soon as I tried it on.',
      photos: [
        'https://images.unsplash.com/photo-1539008835657-9e8e9680c956?w=200',
        'https://images.unsplash.com/photo-1515372039744-b8f02a3ae446?w=200',
      ],
    ),
  ];

  static List<Order> orders = [
    Order(
      orderNumber: '1947034',
      date: '05-12-2019',
      trackingNumber: 'IW3475453455',
      quantity: 3,
      totalAmount: 112,
      status: 'Delivered',
      items: [],
    ),
    Order(
      orderNumber: '1947035',
      date: '06-12-2019',
      trackingNumber: 'IW3475453456',
      quantity: 2,
      totalAmount: 75,
      status: 'Processing',
      items: [],
    ),
  ];
}