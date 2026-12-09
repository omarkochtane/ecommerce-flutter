/// A product returned by GET https://api.escuelajs.co/api/v1/products
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String categoryName;
  final List<String> images;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.categoryName,
    required this.images,
  });

  String get mainImage => images.isNotEmpty ? images.first : '';

  factory Product.fromJson(Map<String, dynamic> json) {
    final category = json['category'];
    final rawImages = (json['images'] as List?) ?? const [];
    return Product(
      id: json['id'] as int,
      title: (json['title'] ?? '').toString(),
      price: (json['price'] as num?)?.toDouble() ?? 0,
      description: (json['description'] ?? '').toString(),
      categoryName:
          category is Map<String, dynamic> ? (category['name'] ?? '').toString() : '',
      images: rawImages
          .map((e) => _cleanImageUrl(e.toString()))
          .where((url) => url.startsWith('http'))
          .toList(),
    );
  }

  /// Some products in the API have malformed URLs such as `["https://..."]`.
  static String _cleanImageUrl(String url) {
    return url.replaceAll(RegExp(r'[\[\]"]'), '').trim();
  }
}
