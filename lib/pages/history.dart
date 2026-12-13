import 'package:material_ui/material_ui.dart';

import '../utils/format.dart';
import '../widgets/app_bottom_nav.dart';

// 1. Model sederhana untuk data riwayat transaksi
class TransactionHistory {
  final String id;
  final String paymentMethod;
  final String dateTime;
  final int amount;
  final String status; // 'Done' atau 'Draft'

  const TransactionHistory({
    required this.id,
    required this.paymentMethod,
    required this.dateTime,
    required this.amount,
    required this.status,
  });
}

// 2. Data dummy riwayat
const List<TransactionHistory> dummyHistory = [
  TransactionHistory(
    id: 'TRX-100-10102030405',
    paymentMethod: 'Tunai',
    dateTime: '24 Jan 2021 • 11:02',
    amount: 125000,
    status: 'Done',
  ),
  TransactionHistory(
    id: 'TRX-100-10102030406',
    paymentMethod: 'Tunai',
    dateTime: '24 Jan 2021 • 11:02',
    amount: 125000,
    status: 'Done',
  ),
  TransactionHistory(
    id: 'TRX-100-10102030407',
    paymentMethod: 'QRIS',
    dateTime: '24 Jan 2021 • 11:15',
    amount: 43000,
    status: 'Draft',
  ),
];

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key, this.email = 'kasir@mamamiamart.com'});

  final String email;

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String _selectedStatus = 'Done'; // Filter tab aktif

  List<TransactionHistory> get _filteredHistory {
    return dummyHistory.where((trx) => trx.status == _selectedStatus).toList();
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color.fromARGB(255, 87, 47, 161);
    final transactions = _filteredHistory;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF8F9FA),
        elevation: 0,
        automaticallyImplyLeading: false,
        title: const Text(
          'Riwayat',
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 22,
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 8),
            // 3. FILTER TAB (DONE & DRAFT)
            Row(
              children: [
                _buildFilterButton('Done', primaryColor),
                const SizedBox(width: 10),
                _buildFilterButton('Draft', primaryColor),
              ],
            ),
            const SizedBox(height: 20),

            // 4. LIST TRANSAKSI
            Expanded(
              child: transactions.isEmpty
                  ? Center(
                      child: Text(
                        'Belum ada transaksi $_selectedStatus',
                        style: TextStyle(color: Colors.grey.shade500),
                      ),
                    )
                  : ListView.separated(
                      itemCount: transactions.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 20),
                      itemBuilder: (context, index) {
                        final trx = transactions[index];
                        return _buildTransactionItem(trx, primaryColor);
                      },
                    ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: AppBottomNav(currentIndex: 2, email: widget.email),
    );
  }

  // Widget tombol filter Done / Draft
  Widget _buildFilterButton(String label, Color primaryColor) {
    final bool isSelected = _selectedStatus == label;

    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedStatus = label;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? primaryColor : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? primaryColor : Colors.grey.shade300,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isSelected ? Colors.white : Colors.grey.shade500,
            fontWeight: FontWeight.w600,
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // Widget satu baris item riwayat
  Widget _buildTransactionItem(TransactionHistory trx, Color primaryColor) {
    final bool isDone = trx.status == 'Done';
    final Color badgeColor = isDone ? primaryColor : Colors.orange.shade700;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Baris 1: Badge status & Tanggal
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: badgeColor),
              ),
              child: Text(
                trx.status,
                style: TextStyle(
                  color: badgeColor,
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            Text(
              trx.dateTime,
              style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
            ),
          ],
        ),
        const SizedBox(height: 10),

        // Baris 2: Metode Pembayaran & Kode Transaksi
        Text(
          '${trx.paymentMethod} • ${trx.id}',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 14,
            color: Colors.black87,
          ),
        ),
        const SizedBox(height: 6),

        // Baris 3: Nominal Rupiah
        Text(
          formatRupiah(trx.amount),
          style: TextStyle(
            color: primaryColor,
            fontWeight: FontWeight.bold,
            fontSize: 15,
          ),
        ),
      ],
    );
  }
}
