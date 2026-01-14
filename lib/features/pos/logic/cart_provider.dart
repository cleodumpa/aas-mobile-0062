import 'package:flutter/material.dart';
import '../../../models/produk_model.dart';

class CartProvider extends ChangeNotifier {
  final Map<String, int> _items = {}; // ID Produk -> Jumlah
  final List<Produk> _productsInCart = [];

  Map<String, int> get items => _items;
  List<Produk> get productsInCart => _productsInCart;

  void tambahProduk(Produk produk) {
    // LOGIKA VALIDASI STOK
    int jumlahSekarang = _items[produk.id] ?? 0;

    if (jumlahSekarang < produk.stok) {
      if (_items.containsKey(produk.id)) {
        _items[produk.id] = _items[produk.id]! + 1;
      } else {
        _items[produk.id] = 1;
        _productsInCart.add(produk);
      }
      notifyListeners();
    } else {
      // Jika stok habis / tidak cukup
      throw Exception("Stok tidak mencukupi!");
    }
  }

  void hapusItem(Produk produk) {
    if (_items.containsKey(produk.id)) {
      if (_items[produk.id]! > 1) {
        _items[produk.id] = _items[produk.id]! - 1;
      } else {
        _items.remove(produk.id);
        _productsInCart.removeWhere((p) => p.id == produk.id);
      }
    }
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _productsInCart.clear();
    notifyListeners();
  }

  int get totalHarga {
    int total = 0;
    for (var produk in _productsInCart) {
      total += produk.harga * (_items[produk.id] ?? 0);
    }
    return total;
  }
}