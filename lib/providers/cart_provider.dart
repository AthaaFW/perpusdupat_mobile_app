import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/app_config.dart';
import '../models/book.dart';

class CartProvider extends ChangeNotifier {
  final List<BookModel> _items = [];

  List<BookModel> get items => List.unmodifiable(_items);
  int get count => _items.length;
  bool get isEmpty => _items.isEmpty;
  bool get isFull => _items.length >= AppConfig.maxCartItems;

  bool contains(int bookId) => _items.any((b) => b.id == bookId);

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(AppConfig.prefCartKey);
    if (raw == null || raw.isEmpty) return;

    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        _items
          ..clear()
          ..addAll(
            decoded
                .whereType<Map<String, dynamic>>()
                .map(BookModel.fromJson),
          );
        notifyListeners();
      }
    } catch (_) {
      // Ignore corrupt cache
    }
  }

  /// Returns null on success or an Indonesian error message if rejected.
  Future<String?> add(BookModel book) async {
    if (contains(book.id)) {
      return "Buku '${book.title}' sudah ada di keranjang.";
    }
    if (isFull) {
      return 'Keranjang penuh (maksimal ${AppConfig.maxCartItems} judul buku).';
    }
    if (!book.isAvailable) {
      return "Maaf, stok buku '${book.title}' sedang kosong.";
    }

    _items.add(book);
    notifyListeners();
    await _persist();
    return null;
  }

  Future<void> remove(int bookId) async {
    _items.removeWhere((b) => b.id == bookId);
    notifyListeners();
    await _persist();
  }

  Future<void> clear() async {
    _items.clear();
    notifyListeners();
    await _persist();
  }

  Future<void> _persist() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_items.map((b) => b.toJson()).toList());
    await prefs.setString(AppConfig.prefCartKey, encoded);
  }
}
