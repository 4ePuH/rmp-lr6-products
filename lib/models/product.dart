class Product {
  final int id;
  final String title;
  final String category;
  final String description;
  final int price;
  final double? rating;
  final int? stock;
  final String thumbnail;
  final String image;

  const Product({
    required this.id,
    required this.title,
    required this.category,
    required this.description,
    required this.price,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    required this.image,
  });

  factory Product.fromJson(
    Map<String, dynamic> json,
    (String, String, String)? translation,
  ) {
    final photos = json['images'] as List? ?? [];
    final image = photos.firstOrNull as String? ?? '';
    final thumbnail = json['thumbnail'] as String? ?? '';
    // Учебный курс для цен DummyJSON в долларах.
    const rublesPerDollar = 82;
    return Product(
      id: json['id'] as int,
      title: translation?.$1 ?? json['title'] as String,
      category: translation?.$2 ?? 'Прочее',
      description: translation?.$3 ?? json['description'] as String? ?? '',
      price: ((json['price'] as num) * rublesPerDollar).round(),
      rating: (json['rating'] as num?)?.toDouble(),
      stock: json['stock'] as int?,
      thumbnail: thumbnail.isEmpty ? image : thumbnail,
      image: image.isEmpty ? thumbnail : image,
    );
  }
}
