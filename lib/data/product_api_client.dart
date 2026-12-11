import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

class ApiException implements Exception {
  final String message;
  ApiException(this.message);
}

class ProductApiClient {
  final http.Client client;
  ProductApiClient(this.client);

  Future<List<dynamic>> getProducts() async {
    final url = Uri.https('dummyjson.com', '/products/category/groceries', {
      'limit': '0',
    });
    final http.Response response;
    try {
      response = await client.get(url).timeout(const Duration(seconds: 15));
    } on TimeoutException {
      throw ApiException('Сервер не отвечает');
    } on http.ClientException {
      throw ApiException('Проверьте подключение к интернету');
    }
    if (response.statusCode != 200) {
      throw ApiException('Ошибка сервера (${response.statusCode})');
    }
    try {
      final data = jsonDecode(utf8.decode(response.bodyBytes));
      if (data is Map && data['products'] is List) return data['products'];
    } on FormatException {
      throw ApiException('Сервер вернул некорректный JSON');
    }
    throw ApiException('В ответе нет списка продуктов');
  }
}
