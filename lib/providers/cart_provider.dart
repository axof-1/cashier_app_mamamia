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

  // Getter total harga seluruh belanjaan
  int get totalPrice {
    int total = 0;
    for (final item in _items) {
      total += item.product.productPrice * item.quantity;
    }
    return total;
  }

  // Pajak (0 sesuai mockup referensi, atau bisa diubah ke (totalPrice * 0.11).round())
  int get taxAmount => 0;

  // Nominal diskon dalam Rupiah
  int get discountAmount => ((totalPrice * _discountPercent) / 100).round();

  // Estimasi tagihan akhir
  int get grandTotal => (totalPrice + taxAmount - discountAmount).clamp(0, 999999999);

  // Cek jumlah quantity untuk 1 produk tertentu (dipakai oleh ProductCard)
  int getQuantity(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.productId == product.productId,
    );
    if (index == -1) return 0;
    return _items[index].quantity;
  }

  // Logika Tambah Produk ke Keranjang
  void addToCart(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.productId == product.productId,
    );

    if (index != -1) {
      // Jika produk sudah ada di keranjang, naikkan quantity-nya
      _items[index].quantity++;
    } else {
      // Jika belum ada, masukkan sebagai item baru dengan quantity 1
      _items.add(CartItem(product: product, quantity: 1));
    }

    notifyListeners(); // Kirim sinyal ke seluruh UI yang mendengarkan
  }

  // Logika Kurangi / Hapus Produk dari Keranjang
  void removeFromCart(Product product) {
    final index = _items.indexWhere(
      (item) => item.product.productId == product.productId,
    );

    if (index != -1) {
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

