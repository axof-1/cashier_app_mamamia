import 'package:flutter/foundation.dart';
import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  // data keranjang (private)
  final List<CartItem> _items = [];

  // getter agar bisa dibaca dari luar
  List<CartItem> get items => _items;

  // jumlah seluruh barang (total quantity)
  int get jumlahItem {
    int total = 0;
    for (final item in _items) {
      total += item.quantity;
    }
    return total;
  }

  // total harga seluruh barang
  int get totalHarga {
    int total = 0;
    for (final item in _items) {
      total += item.quantity * item.product.productPrice;
    }
    return total;
  }

  // tambah 1 produk ke keranjang
  void tambah(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.productId == product.productId,
    );
    if (index == -1) {
      // belum ada di keranjang: masukkan baru dengan jumlah 1
      _items.add(CartItem(product: product, quantity: 1));
    } else {
      // sudah ada: naikkan jumlahnya
      _items[index].quantity++;
    }
    notifyListeners();
  }

  // kurangi 1 produk dari keranjang
  void kurang(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.productId == product.productId,
    );
    if (index == -1) return; // tidak ada di keranjang, tidak ada yang dikurangi

    if (_items[index].quantity > 1) {
      _items[index].quantity--;
    } else {
      _items.removeAt(index);
    }
    notifyListeners();
  }

  // berapa jumlah produk ini di keranjang? (0 jika belum ada)
  int jumlahDari(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.productId == product.productId,
    );
    return index == -1 ? 0 : _items[index].quantity;
  }
}
