import 'package:flutter/foundation.dart';

import '../data/product_api_client.dart';
import '../data/product_repository.dart';
import '../models/product.dart';

enum SortType {
  original('По умолчанию'),
  cheap('Сначала дешевле'),
  expensive('Сначала дороже'),
  rating('По рейтингу'),
  name('По названию');

  final String label;
  const SortType(this.label);
}

class ProductState extends ChangeNotifier {
  final ProductRepository repository;
  ProductState(this.repository);

  List<Product> products = [];
  final favorites = <int>{};
  bool loading = false;
  String? error;
  String query = '';
  String? category;
  int? minPrice, maxPrice;
  SortType sort = SortType.original;

  Future<void> load() async {
    if (loading) return;
    loading = true;
    error = null;
    notifyListeners();
    try {
      products = await repository.getProducts();
    } on ApiException catch (e) {
      error = e.message;
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  List<String> get categories =>
      products.map((p) => p.category).toSet().toList()..sort();

  List<Product> get savedProducts =>
      products.where((p) => favorites.contains(p.id)).toList();

  String normalize(String text) =>
      text.trim().toLowerCase().replaceAll('ё', 'е');

  List<Product> get visibleProducts {
    final text = normalize(query);
    final result = products.where((p) {
      if (category != null && category != p.category) return false;
      if (minPrice != null && p.price < minPrice!) return false;
      if (maxPrice != null && p.price > maxPrice!) return false;
      return normalize(p.title).contains(text);
    }).toList();

    switch (sort) {
      case SortType.original:
        break;
      case SortType.cheap:
        result.sort((a, b) => a.price.compareTo(b.price));
      case SortType.expensive:
        result.sort((a, b) => b.price.compareTo(a.price));
      case SortType.rating:
        result.sort((a, b) => (b.rating ?? 0).compareTo(a.rating ?? 0));
      case SortType.name:
        result.sort((a, b) => normalize(a.title).compareTo(normalize(b.title)));
    }
    return result;
  }

  void search(String value) {
    query = value;
    notifyListeners();
  }

  void setCategory(String? value) {
    category = value;
    notifyListeners();
  }

  void setSort(SortType value) {
    sort = value;
    notifyListeners();
  }

  void setPrices(int? min, int? max) {
    minPrice = min;
    maxPrice = max;
    notifyListeners();
  }

  void toggleFavorite(int id) {
    if (favorites.contains(id)) {
      favorites.remove(id);
    } else {
      favorites.add(id);
    }
    notifyListeners();
  }

  void reset() {
    category = null;
    query = '';
    sort = SortType.original;
    setPrices(null, null);
  }
}
