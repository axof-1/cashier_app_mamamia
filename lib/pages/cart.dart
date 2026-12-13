import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../utils/format.dart';
import '../models/cart_item.dart';
import '../widgets/app_bottom_nav.dart';
import '../providers/cart_provider.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key, this.email = 'kasir@mamamiamart.com'});

  final String email;

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String _formatPercent(double value) {
    if (value % 1 == 0) {
      return '${value.toInt()}%';
    }
    return '${value.toString().replaceAll('.', ',')}%';
  }

  // 1. State pencarian yang sudah ada sebelumnya
  final TextEditingController _searchController = TextEditingController();
  String _kataKunci = '';

  // 2. State tambahan untuk menyimpan catatan per produk
  final Map<int, String> _notes = {};

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<CartItem> _filterItems(List<CartItem> items) {
    return items
        .where(
          (item) => item.product.productName.toLowerCase().contains(
            _kataKunci.toLowerCase(),
          ),
        )
        .toList();
  }

  // MODAL BOTTOM SHEET 1: TENTUKAN NILAI DISKON
  void _showDiscountSheet(BuildContext context, double currentDiscount) {
    const primaryColor = Color.fromARGB(255, 87, 47, 161);
    final initialText = currentDiscount > 0
        ? (currentDiscount % 1 == 0
              ? currentDiscount.toInt().toString()
              : currentDiscount.toString())
        : '';
    final controller = TextEditingController(text: initialText);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Tentukan Nilai Diskon',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                autofocus: true,
                decoration: InputDecoration(
                  hintText: 'Contoh: 15',
                  suffixText: '%',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    final normalized = controller.text.trim().replaceAll(
                      ',',
                      '.',
                    );
                    final parsed = double.tryParse(normalized) ?? 0;
                    context.read<CartProvider>().setDiscount(parsed);
                    Navigator.pop(sheetContext);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Terapkan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // MODAL BOTTOM SHEET 2: TOTAL BAYAR (PROSES PEMBAYARAN)
  void _showPaymentSheet(BuildContext context, int estimasiTagihan) {
    const primaryColor = Color.fromARGB(255, 87, 47, 161);
    final payController = TextEditingController(text: '$estimasiTagihan');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 12,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 48,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total Bayar',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  Text(
                    'Tagihan: ${formatRupiah(estimasiTagihan)}',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: payController,
                keyboardType: TextInputType.number,
                autofocus: true,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
                decoration: InputDecoration(
                  prefixText: 'Rp ',
                  filled: true,
                  fillColor: Colors.grey.shade100,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () {
                    final paid = int.tryParse(payController.text.trim()) ?? 0;
                    if (paid < estimasiTagihan) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Nominal pembayaran kurang dari tagihan!',
                          ),
                        ),
                      );
                      return;
                    }

                    final kembalian = paid - estimasiTagihan;
                    context.read<CartProvider>().clearCart();
                    setState(() {
                      _notes.clear();
                    });
                    Navigator.pop(sheetContext);

                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Pembayaran berhasil! Kembalian: ${formatRupiah(kembalian)}',
                        ),
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: const Text(
                    'Lanjutkan',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // DIALOG TAMBAH CATATAN PER ITEM
  void _showNoteDialog(int productId, String productName) {
    final noteController = TextEditingController(text: _notes[productId] ?? '');
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          'Catatan: $productName',
          style: const TextStyle(fontSize: 16),
        ),
        content: TextField(
          controller: noteController,
          decoration: const InputDecoration(
            hintText: 'Contoh: Tanpa plastik / pedas',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () {
              setState(() {
                _notes[productId] = noteController.text.trim();
              });
              Navigator.pop(dialogContext);
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color.fromARGB(255, 87, 47, 161);
    final cart = context.watch<CartProvider>();
    final items = cart.items;
    final tampil = _filterItems(items);

    // Kalkulasi tagihan (tetap mempertahankan pajak 11% + diskon dari provider)
    final int subtotal = cart.totalPrice;
    final int pajak = (subtotal * 0.11).round();
    final int diskon = ((subtotal * cart.discountPercent) / 100).round();
    final int estimasiTagihan = (subtotal + pajak - diskon).clamp(0, 999999999);

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: primaryColor),
        title: const Text(
          'Daftar Pesanan',
          style: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
        ),
      ),
      body: items.isEmpty
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 64,
                    color: Colors.grey,
                  ),
                  SizedBox(height: 12),
                  Text('Keranjang kosong'),
                ],
              ),
            )
          : Column(
              children: [
                // Kolom pencarian yang sudah kamu buat sebelumnya
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
                  child: TextField(
                    controller: _searchController,
                    decoration: const InputDecoration(
                      labelText: 'Cari pesanan',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.all(Radius.circular(12)),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() {
                        _kataKunci = value;
                      });
                    },
                  ),
                ),

                // Konten yang bisa di-scroll (Daftar Pesanan + Detail Transaksi)
                Expanded(
                  child: tampil.isEmpty
                      ? const Center(child: Text('Pesanan tidak ditemukan'))
                      : SingleChildScrollView(
                          child: Column(
                            children: [
                              // BLOK 1: DAFTAR PESANAN & + DISKON
                              Container(
                                color: Colors.white,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        const Text(
                                          'Pesanan',
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const Divider(height: 24),
                                    ListView.separated(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: tampil.length,
                                      separatorBuilder: (context, index) =>
                                          const Divider(height: 24),
                                      itemBuilder: (context, index) {
                                        final item = tampil[index];
                                        final note =
                                            _notes[item.product.productId] ??
                                            '';

                                        return Row(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            // Gambar produk tetap dipertahankan
                                            ClipRRect(
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              child: Image.asset(
                                                item.product.productImage,
                                                width: 64,
                                                height: 64,
                                                fit: BoxFit.cover,
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    item.product.productName,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 15,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text.rich(
                                                    TextSpan(
                                                      children: [
                                                        TextSpan(
                                                          text: formatRupiah(
                                                            item
                                                                .product
                                                                .productPrice,
                                                          ),
                                                          style:
                                                              const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                        ),
                                                        TextSpan(
                                                          text: ' / pcs',
                                                          style: TextStyle(
                                                            color: Colors
                                                                .grey
                                                                .shade600,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  if (note.isNotEmpty) ...[
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      'Catatan: $note',
                                                      style: TextStyle(
                                                        fontSize: 12,
                                                        color: Colors
                                                            .grey
                                                            .shade600,
                                                        fontStyle:
                                                            FontStyle.italic,
                                                      ),
                                                    ),
                                                  ],
                                                  const SizedBox(height: 12),
                                                  Row(
                                                    mainAxisAlignment:
                                                        MainAxisAlignment
                                                            .spaceBetween,
                                                    children: [
                                                      OutlinedButton(
                                                        onPressed: () =>
                                                            _showNoteDialog(
                                                              item
                                                                  .product
                                                                  .productId,
                                                              item
                                                                  .product
                                                                  .productName,
                                                            ),
                                                        style: OutlinedButton.styleFrom(
                                                          foregroundColor:
                                                              primaryColor,
                                                          side: const BorderSide(
                                                            color: primaryColor,
                                                          ),
                                                          padding:
                                                              const EdgeInsets.symmetric(
                                                                horizontal: 12,
                                                                vertical: 4,
                                                              ),
                                                          minimumSize:
                                                              Size.zero,
                                                          shape: RoundedRectangleBorder(
                                                            borderRadius:
                                                                BorderRadius.circular(
                                                                  6,
                                                                ),
                                                          ),
                                                        ),
                                                        child: const Text(
                                                          '+ Catatan',
                                                          style: TextStyle(
                                                            fontSize: 12,
                                                          ),
                                                        ),
                                                      ),
                                                      Row(
                                                        children: [
                                                          InkWell(
                                                            onTap: () => context
                                                                .read<
                                                                  CartProvider
                                                                >()
                                                                .removeFromCart(
                                                                  item.product,
                                                                ),
                                                            child: Container(
                                                              padding:
                                                                  const EdgeInsets.all(
                                                                    4,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                border: Border.all(
                                                                  color:
                                                                      primaryColor,
                                                                ),
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      6,
                                                                    ),
                                                              ),
                                                              child: const Icon(
                                                                Icons.remove,
                                                                size: 16,
                                                                color:
                                                                    primaryColor,
                                                              ),
                                                            ),
                                                          ),
                                                          Padding(
                                                            padding:
                                                                const EdgeInsets.symmetric(
                                                                  horizontal:
                                                                      14,
                                                                ),
                                                            child: Text(
                                                              '${item.quantity}',
                                                              style: const TextStyle(
                                                                fontWeight:
                                                                    FontWeight
                                                                        .bold,
                                                              ),
                                                            ),
                                                          ),
                                                          InkWell(
                                                            onTap: () => context
                                                                .read<
                                                                  CartProvider
                                                                >()
                                                                .addToCart(
                                                                  item.product,
                                                                ),
                                                            child: Container(
                                                              padding:
                                                                  const EdgeInsets.all(
                                                                    4,
                                                                  ),
                                                              decoration: BoxDecoration(
                                                                color:
                                                                    primaryColor,
                                                                borderRadius:
                                                                    BorderRadius.circular(
                                                                      6,
                                                                    ),
                                                              ),
                                                              child: const Icon(
                                                                Icons.add,
                                                                size: 16,
                                                                color: Colors
                                                                    .white,
                                                              ),
                                                            ),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 10),

                              // BLOK 2: DETAIL TRANSAKSI
                              Container(
                                color: Colors.white,
                                padding: const EdgeInsets.all(16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      'Detail Transaksi',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const Divider(height: 24),
                                    _baris(
                                      'Jumlah pesanan',
                                      '${cart.totalItems}',
                                    ),
                                    _baris('Subtotal', formatRupiah(subtotal)),
                                    _baris('Pajak (11%)', formatRupiah(pajak)),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Row(
                                            children: [
                                              Text(
                                                cart.discountPercent > 0
                                                    ? 'Diskon (${_formatPercent(cart.discountPercent)})'
                                                    : 'Diskon',
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  color: Colors.grey.shade700,
                                                ),
                                              ),
                                              const SizedBox(width: 8),
                                              MouseRegion(
                                                cursor:
                                                    SystemMouseCursors.click,
                                                child: GestureDetector(
                                                  onTap: () =>
                                                      _showDiscountSheet(
                                                        context,
                                                        cart.discountPercent,
                                                      ),
                                                  child: Text(
                                                    cart.discountPercent > 0
                                                        ? 'Ubah'
                                                        : '(+ Diskon)',
                                                    style: const TextStyle(
                                                      color: primaryColor,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      fontSize: 12,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Text(
                                            diskon > 0
                                                ? '- ${formatRupiah(diskon)}'
                                                : formatRupiah(0),
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const Divider(height: 24),
                                    _baris(
                                      'Estimasi Tagihan',
                                      formatRupiah(estimasiTagihan),
                                      tebal: true,
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                ),

                // BLOK 3: TOMBOL AKSI BAWAH (DRAFT, HAPUS, LANJUTKAN)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      top: BorderSide(color: Colors.grey.shade200),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      'Pesanan disimpan sebagai Draft',
                                    ),
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryColor,
                                side: const BorderSide(color: primaryColor),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Draft',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Hapus Pesanan?'),
                                    content: const Text(
                                      'Semua item di keranjang akan dihapus.',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Batal'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () {
                                          context
                                              .read<CartProvider>()
                                              .clearCart();
                                          setState(() {
                                            _notes.clear();
                                          });
                                          Navigator.pop(ctx);
                                        },
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.red,
                                          foregroundColor: Colors.white,
                                        ),
                                        child: const Text('Hapus'),
                                      ),
                                    ],
                                  ),
                                );
                              },
                              style: OutlinedButton.styleFrom(
                                foregroundColor: primaryColor,
                                side: const BorderSide(color: primaryColor),
                                padding: const EdgeInsets.symmetric(
                                  vertical: 12,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: const Text(
                                'Hapus',
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () =>
                              _showPaymentSheet(context, estimasiTagihan),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            'Lanjutkan',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      bottomNavigationBar: AppBottomNav(currentIndex: 2, email: widget.email),
    );
  }

  Widget _baris(String label, String nilai, {bool tebal = false}) {
    final gaya = TextStyle(
      fontWeight: tebal ? FontWeight.bold : FontWeight.normal,
      fontSize: tebal ? 15 : 13,
      color: tebal ? Colors.black : Colors.grey.shade700,
    );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: gaya),
          Text(
            nilai,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: tebal ? 15 : 13,
            ),
          ),
        ],
      ),
    );
  }
}
