import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/auth_user.dart';
import '../models/product.dart';

class LocalStorageService {
  static const _savedUserKey = 'saved_user';
  static const _cachedProductsKey = 'cached_products';

  final SharedPreferences prefs;

  LocalStorageService(this.prefs);

  Future<void> saveUser(AuthUser user) async {
    await prefs.setString(_savedUserKey, jsonEncode(user.toJson()));
  }

  Future<AuthUser?> getSavedUser() async {
    final raw = prefs.getString(_savedUserKey);
    if (raw == null) return null;
    final json = jsonDecode(raw) as Map<String, dynamic>;
    return AuthUser.fromJson(json);
  }

  Future<void> clearUser() async {
    await prefs.remove(_savedUserKey);
  }

  Future<void> cacheProducts(List<Product> products) async {
    final list = products
        .map((product) => jsonEncode(product.toJson()))
        .toList();
    await prefs.setStringList(_cachedProductsKey, list);
  }

  List<Product> getCachedProducts() {
    final raw = prefs.getStringList(_cachedProductsKey) ?? [];
    return raw
        .map(
          (item) => Product.fromJson(jsonDecode(item) as Map<String, dynamic>),
        )
        .toList();
  }
}
