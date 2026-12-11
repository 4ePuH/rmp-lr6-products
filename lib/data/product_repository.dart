import '../models/product.dart';
import 'product_api_client.dart';
import 'translations.dart';

class ProductRepository {
  final ProductApiClient api;
  ProductRepository(this.api);

  Future<List<Product>> getProducts() async {
    final items = await api.getProducts();
    final products = <Product>[];
    try {
      for (final item in items) {
        final json = item as Map<String, dynamic>;
        final name = json['title'] as String;
        final translation = translations[name];
        products.add(Product.fromJson(json, translation));
      }
    } on TypeError {
      throw ApiException('Не удалось прочитать данные о продуктах');
    }
    return products;
  }
}
