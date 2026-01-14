import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:intl/intl.dart';

class LaporanScreen extends StatefulWidget {
  const LaporanScreen({super.key});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  final _supabase = Supabase.instance.client;
  bool _isLoading = true;
  List<Map<String, dynamic>> _riwayatTransaksi = [];
  int _totalOmzet = 0;

  final Color primaryColor = const Color(0xFF1E3A8A);
  final Color accentColor = const Color(0xFF3B82F6);

  @override
  void initState() {
    super.initState();
    _ambilDataLaporan();
  }

  Future<void> _ambilDataLaporan() async {
    try {
      // Mengambil data transaksi diurutkan dari yang terbaru
      final response = await _supabase
          .from('transaksi')
          .select()
          .order('tanggal', ascending: false);

      int omzet = 0;
      for (var item in response) {
        omzet += (item['total_harga'] as int);
      }

      if (mounted) {
        setState(() {
          _riwayatTransaksi = List<Map<String, dynamic>>.from(response);
          _totalOmzet = omzet;
          _isLoading = false;
        });
      }
    } catch (e) {
      debugPrint("Error ambil laporan: $e");
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: const Text("LAPORAN PENJUALAN", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header Statistik
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(30),
                      bottomRight: Radius.circular(30),
                    ),
                  ),
                  child: Row(
                    children: [
                      _buildStatCard("Total Transaksi", _riwayatTransaksi.length.toString(), Icons.shopping_bag),
                      const SizedBox(width: 15),
                      _buildStatCard("Total Omzet", fmt.format(_totalOmzet), Icons.payments),
                    ],
                  ),
                ),
                
                const Padding(
                  padding: EdgeInsets.fromLTRB(20, 20, 20, 10),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text("RIWAYAT TRANSAKSI", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.grey)),
                  ),
                ),

                // Daftar Riwayat
                Expanded(
                  child: _riwayatTransaksi.isEmpty
                      ? const Center(child: Text("Belum ada transaksi"))
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _riwayatTransaksi.length,
                          itemBuilder: (context, index) {
                            final trx = _riwayatTransaksi[index];
                            final DateTime tgl = DateTime.parse(trx['tanggal']);
                            final String tglFormat = DateFormat('dd MMM yyyy, HH:mm').format(tgl);

                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(15),
                                boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)],
                              ),
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: _getMetodeColor(trx['metode_pembayaran']).withOpacity(0.1),
                                  child: Icon(_getMetodeIcon(trx['metode_pembayaran']), color: _getMetodeColor(trx['metode_pembayaran']), size: 20),
                                ),
                                title: Text(fmt.format(trx['total_harga']), style: const TextStyle(fontWeight: FontWeight.bold)),
                                subtitle: Text(tglFormat, style: const TextStyle(fontSize: 12)),
                                trailing: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(trx['metode_pembayaran'], style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: accentColor)),
                                    const Text("Berhasil", style: TextStyle(fontSize: 10, color: Colors.green)),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(15),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.15),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: Colors.white70, size: 20),
            const SizedBox(height: 10),
            Text(title, style: const TextStyle(color: Colors.white70, fontSize: 11)),
            Text(value, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold), overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }

  IconData _getMetodeIcon(String metode) {
    if (metode == 'QRIS') return Icons.qr_code_scanner;
    if (metode == 'Transfer') return Icons.account_balance;
    return Icons.money;
  }

  Color _getMetodeColor(String metode) {
    if (metode == 'QRIS') return Colors.purple;
    if (metode == 'Transfer') return Colors.orange;
    return Colors.green;
  }
}