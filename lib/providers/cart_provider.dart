import 'package:material_ui/material_ui.dart';

import '../models/cart_item.dart';
import '../models/product.dart';

class CartProvider with ChangeNotifier {
  // Private state: daftar item beserta kuantitasnya di keranjang
  final List<CartItem> _items = [];
  double _discountPercent = 0;

  // Getter untuk membaca daftar item dari luar
  List<CartItem> get items => _items;
  double get discountPercent => _discountPercent;

  // Getter total seluruh kuantitas barang di keranjang
  int get totalItems {
    int total = 0;
    for (final item in _items) {
      total += item.quantity;
    }
    return total;
  }

  // Getter totalAmount (double) untuk mengkalkulasi total harga otomatis
  double get totalAmount {
    var total = 0.0;
    for (var item in _items) {
      total += item.price * item.quantity;
    }
    return total;
  }

  // Getter pembantu (int) agar kompatibel dengan formatRupiah(int) di CatalogPage
  int get totalPrice => totalAmount.round();

  // Pajak (0 sesuai mockup referensi, atau bisa diubah ke (totalPrice * 0.11).round())
  int get taxAmount => 0;

  // Nominal diskon dalam Rupiah
  int get discountAmount => ((totalPrice * _discountPercent) / 100).round();

  // Estimasi tagihan akhir
  int get grandTotal =>
      (totalPrice + taxAmount - discountAmount).clamp(0, 999999999);

  // Cek jumlah quantity untuk 1 produk tertentu (dipakai oleh ProductCard)
  int getQuantity(Product product) {
    final id = product.productId.toString();
    final index = _items.indexWhere((item) => item.id == id);
    if (index == -1) return 0;
    return _items[index].quantity;
  }

  // Logika Tambah Produk ke Keranjang
  void addToCart(Product product) {
    final id = product.productId.toString();
    final index = _items.indexWhere((item) => item.id == id);

    if (index >= 0) {
      _items[index].quantity++;
    } else {
      _items.add(
        CartItem(
          id: id,
          title: product.productName,
          price: product.productPrice.toDouble(),
          image: product.productImage,
          quantity: 1,
        ),
      );
    }

    notifyListeners(); // Kirim sinyal ke seluruh UI yang mendengarkan
  }

  // Logika Kurangi / Hapus Produk dari Keranjang
  // Kurangi produk dari CatalogPage
  void removeFromCart(Product product) {
    decrementQuantity(product.productId.toString());
  }

  // SESI 8: 1. Logika Menambah Kuantitas Barang
  void incrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      _items[index].quantity++;
      notifyListeners();
    }
  }

  // SESI 8: 2. Logika Mengurangi Kuantitas & Auto-Remove saat 0
  void decrementQuantity(String id) {
    final index = _items.indexWhere((item) => item.id == id);
    if (index >= 0) {
      if (_items[index].quantity > 1) {
        _items[index].quantity--;
      } else {
        _items.removeAt(index);
      }
      notifyListeners();
    }
  }

  // Mengatur persentase diskon dari bottom sheet
  void setDiscount(double percent) {
    _discountPercent = percent.clamp(0, 100);
    notifyListeners();
  }

  // Mengosongkan keranjang & mereset diskon (untuk tombol Hapus / selesai bayar)
  void clearCart() {
    _items.clear();
    _discountPercent = 0;
    notifyListeners();
  }
}
