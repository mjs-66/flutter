import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/products.dart';

class CartLine {
  CartLine({required this.productId, required this.size, this.qty = 1});

  final String productId;
  final int size;
  int qty;

  Product get product => sampleProducts.firstWhere((p) => p.id == productId);

  Map<String, Object> toJson() => {'id': productId, 'size': size, 'qty': qty};
}

class Cart extends ChangeNotifier {
  static const _key = 'kao-cart-v1';

  final List<CartLine> _lines = [];
  List<CartLine> get lines => List.unmodifiable(_lines);

  int get count => _lines.fold(0, (s, l) => s + l.qty);
  int get subtotal => _lines.fold(0, (s, l) => s + l.qty * l.product.price);
  int get shipping =>
      _lines.isEmpty || subtotal >= freeShippingFrom ? 0 : shippingFee;
  int get total => subtotal + shipping;

  Future<void> restore() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) {
        return;
      }
      final ids = sampleProducts.map((p) => p.id).toSet();
      _lines
        ..clear()
        ..addAll(
          (jsonDecode(raw) as List)
              .cast<Map<String, dynamic>>()
              .where((j) => ids.contains(j['id']))
              .map(
                (j) => CartLine(
                  productId: j['id'] as String,
                  size: j['size'] as int,
                  qty: j['qty'] as int,
                ),
              ),
        );
      notifyListeners();
    } catch (_) {}
  }

  void add(Product p, int size) {
    final i = _lines.indexWhere((l) => l.productId == p.id && l.size == size);
    if (i >= 0) {
      _lines[i].qty++;
    } else {
      _lines.add(CartLine(productId: p.id, size: size));
    }
    _changed();
  }

  void increment(CartLine line) {
    line.qty++;
    _changed();
  }

  void decrement(CartLine line) {
    if (--line.qty <= 0) {
      _lines.remove(line);
    }
    _changed();
  }

  void clear() {
    _lines.clear();
    _changed();
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _key,
        jsonEncode(_lines.map((l) => l.toJson()).toList()),
      );
    } catch (_) {}
  }
}
