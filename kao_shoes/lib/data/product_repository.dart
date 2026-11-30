import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import 'products.dart';

/// Where the product list on screen came from.
enum ProductSource { cache, network }

/// Loads products with stale-while-revalidate: return the cached list right
/// away if there is one, then fetch the fresh list and update the cache.
class ProductRepository {
  ProductRepository({this.networkDelay = const Duration(milliseconds: 1100)});

  static const _cacheKey = 'kao-products-v1';

  /// Pretend network latency for the sample API.
  final Duration networkDelay;

  Future<List<Product>?> readCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_cacheKey);
      if (raw == null) {
        return null;
      }
      return (jsonDecode(raw) as List)
          .map((e) => Product.fromJson((e as Map).cast<String, dynamic>()))
          .toList();
    } catch (_) {
      // A broken or unreadable cache is the same as no cache.
      return null;
    }
  }

  Future<List<Product>> fetch() async {
    await Future<void>.delayed(networkDelay);
    final fresh = sampleProducts;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _cacheKey,
        jsonEncode(fresh.map((p) => p.toJson()).toList()),
      );
    } catch (_) {
      // Caching is a convenience; the page still works without it.
    }
    return fresh;
  }

  Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_cacheKey);
    } catch (_) {}
  }
}
