import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product.dart';

class ApiService {
  final String baseUrl;

  ApiService({this.baseUrl = 'https://fakestoreapi.com'});

  Future<List<Product>> fetchProducts() async {
    final uri = Uri.parse('$baseUrl/products');
    final response = await http.get(uri).timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal memuat produk dari server');
    }

    final body = jsonDecode(response.body) as List<dynamic>;
    return body
        .map((item) => Product.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<Product> createProduct(Product product) async {
    final uri = Uri.parse('$baseUrl/products');
    final response = await http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'title': product.title,
            'price': product.price,
            'description': product.description,
            'image': product.image,
            'category': product.category,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200 && response.statusCode != 201) {
      throw Exception('Gagal membuat produk');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return Product.fromJson(body);
  }

  Future<Product> updateProduct(Product product) async {
    final uri = Uri.parse('$baseUrl/products/${product.id}');
    final response = await http
        .put(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'title': product.title,
            'price': product.price,
            'description': product.description,
            'image': product.image,
            'category': product.category,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal memperbarui produk');
    }

    final body = jsonDecode(response.body) as Map<String, dynamic>;
    return Product.fromJson(body);
  }

  Future<void> deleteProduct(int id) async {
    final uri = Uri.parse('$baseUrl/products/$id');
    final response = await http
        .delete(uri)
        .timeout(const Duration(seconds: 10));

    if (response.statusCode != 200) {
      throw Exception('Gagal menghapus produk');
    }
  }
}
