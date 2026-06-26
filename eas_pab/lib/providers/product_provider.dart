import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/api_service.dart';
import '../services/local_storage_service.dart';

class ProductProvider extends ChangeNotifier {
  ProductProvider({required this.apiService, required this.localStorage}) {
    loadProducts();
  }

  final ApiService apiService;
  final LocalStorageService localStorage;

  List<Product> products = [];
  bool isLoading = true;
  String? errorMessage;
  String searchQuery = '';
  String selectedCategory = 'All';

  bool get hasProducts => products.isNotEmpty;
  List<Product> get featuredProducts => products.take(5).toList();

  List<Product> get filteredProducts {
    final queryLower = searchQuery.toLowerCase();
    return products.where((product) {
      final matchesQuery =
          queryLower.isEmpty ||
          product.title.toLowerCase().contains(queryLower) ||
          product.description.toLowerCase().contains(queryLower) ||
          product.category.toLowerCase().contains(queryLower);
      final matchesCategory =
          selectedCategory == 'All' || product.category == selectedCategory;
      return matchesQuery && matchesCategory;
    }).toList();
  }

  List<String> get categories => [
    'All',
    ...{for (final item in products) item.category},
  ];

  Future<void> loadProducts() async {
    isLoading = true;
    notifyListeners();

    try {
      products = await apiService.fetchProducts();
      await localStorage.cacheProducts(products);
      errorMessage = null;
    } catch (error) {
      products = localStorage.getCachedProducts();
      errorMessage = products.isEmpty
          ? 'Gagal memuat produk. Periksa koneksi internet.'
          : null;
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }

  Product? findById(int id) {
    for (final product in products) {
      if (product.id == id) {
        return product;
      }
    }
    return null;
  }

  Future<void> refreshProducts() async {
    await loadProducts();
  }

  Future<Product> addProduct(Product product) async {
    final created = await apiService.createProduct(product);
    products.insert(0, created);
    await localStorage.cacheProducts(products);
    notifyListeners();
    return created;
  }

  Future<Product> editProduct(Product product) async {
    final updated = await apiService.updateProduct(product);
    final index = products.indexWhere((item) => item.id == updated.id);
    if (index != -1) {
      products[index] = updated;
      await localStorage.cacheProducts(products);
      notifyListeners();
    }
    return updated;
  }

  Future<void> removeProduct(int id) async {
    await apiService.deleteProduct(id);
    products.removeWhere((product) => product.id == id);
    await localStorage.cacheProducts(products);
    notifyListeners();
  }

  void updateSearchQuery(String query) {
    searchQuery = query;
    notifyListeners();
  }

  void selectCategory(String category) {
    selectedCategory = category;
    notifyListeners();
  }

  void updateStock(int productId, int delta) {
    final index = products.indexWhere((product) => product.id == productId);
    if (index == -1) return;
    final product = products[index];
    final updatedStock = (product.stock + delta).clamp(0, 99);
    products[index] = Product(
      id: product.id,
      title: product.title,
      description: product.description,
      price: product.price,
      image: product.image,
      category: product.category,
      stock: updatedStock,
    );
    notifyListeners();
  }
}
