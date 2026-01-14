import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Import sesuai nama project kamu
import 'package:smart_cashier_supabase/models/produk_model.dart';
import 'package:smart_cashier_supabase/features/pos/logic/cart_provider.dart';
import 'package:smart_cashier_supabase/features/pos/logic/produk_service.dart';
import 'package:smart_cashier_supabase/features/pos/ui/tambah_produk_screen.dart';
import 'package:smart_cashier_supabase/features/pos/ui/laporan_screen.dart';

class PosScreen extends StatefulWidget {
  const PosScreen({super.key});

  @override
  State<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends State<PosScreen> {
  final ProdukService _produkService = ProdukService();
  final _supabase = Supabase.instance.client;
  
  List<Produk> _daftarProduk = [];
  List<Produk> _filteredProduk = []; // Variabel baru untuk hasil pencarian
  final TextEditingController _searchController = TextEditingController(); // Controller search bar
  
  bool _isLoading = true;
  int _pemasukanHariIni = 0;

  // Tema Warna Modern
  final Color primaryColor = const Color(0xFF1E3A8A); 
  final Color accentColor = const Color(0xFF3B82F6); 
  final Color backgroundColor = const Color(0xFFF8FAFC); 

  @override
  void initState() {
    super.initState();
    _muatData();
    _hitungPemasukanHariIni();
  }

  Future<void> _muatData() async {
    try {
      final data = await _produkService.fetchProduk();
      if (mounted) {
        setState(() {
          _daftarProduk = data;
          _filteredProduk = data; // Awalnya tampilkan semua produk
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  // LOGIKA PENCARIAN
  void _filterProduk(String query) {
    setState(() {
      _filteredProduk = _daftarProduk
          .where((produk) => produk.nama.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  Future<void> _handleLogout() async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Logout"),
        content: const Text("Apakah kamu yakin ingin keluar dari aplikasi?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("BATAL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("KELUAR", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      await _supabase.auth.signOut();
      if (mounted) {
        Navigator.pushNamedAndRemoveUntil(context, '/login', (route) => false);
      }
    }
  }

  Future<void> _hapusProdukPermanen(String id, String nama) async {
    final konfirmasi = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Hapus Produk?"),
        content: Text("Yakin ingin menghapus '$nama' secara permanen?"),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text("BATAL")),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.pop(context, true), 
            child: const Text("HAPUS", style: TextStyle(color: Colors.white))
          ),
        ],
      ),
    );

    if (konfirmasi == true) {
      try {
        await _supabase.from('produk').delete().eq('id', id);
        _muatData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$nama telah dihapus"), behavior: SnackBarBehavior.floating));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Gagal: $e"), backgroundColor: Colors.red));
        }
      }
    }
  }

  Future<void> _hitungPemasukanHariIni() async {
    try {
      final now = DateTime.now();
      final awalHari = DateTime(now.year, now.month, now.day).toIso8601String();
      final akhirHari = DateTime(now.year, now.month, now.day, 23, 59, 59).toIso8601String();
      final response = await _supabase.from('transaksi').select('total_harga').gte('tanggal', awalHari).lte('tanggal', akhirHari);
      int total = 0;
      for (var item in response) {
        total += (item['total_harga'] as int);
      }
      if (mounted) setState(() => _pemasukanHariIni = total);
    } catch (e) {
      debugPrint("Gagal hitung: $e");
    }
  }

  Future<void> _updateStokDatabase(Map<String, int> itemsDibeli) async {
    try {
      for (var entry in itemsDibeli.entries) {
        final currentData = await _supabase.from('produk').select('stok').eq('id', entry.key).single();
        int stokBaru = (currentData['stok'] as int) - entry.value;
        await _supabase.from('produk').update({'stok': stokBaru}).eq('id', entry.key);
      }
    } catch (e) {
      debugPrint("Gagal update stok: $e");
    }
  }

  @override
  Widget build(BuildContext context) {
    final fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);

    return Scaffold(
      backgroundColor: backgroundColor,
      appBar: AppBar(
        elevation: 0,
        centerTitle: false,
        title: const Text("TOKO SANJAYA", style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1.2)),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.analytics_outlined), onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LaporanScreen()))),
          IconButton(icon: const Icon(Icons.logout_rounded), onPressed: _handleLogout),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                // Header Pemasukan
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(25), bottomRight: Radius.circular(25)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text("Pendapatan Hari Ini", style: TextStyle(color: Colors.white70, fontSize: 14)),
                      const SizedBox(height: 5),
                      Text(fmt.format(_pemasukanHariIni), style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),

                // FITUR SEARCH BAR
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 15, 20, 0),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _filterProduk,
                    decoration: InputDecoration(
                      hintText: "Cari produk di Toko Sanjaya...",
                      prefixIcon: const Icon(Icons.search, color: Color(0xFF1E3A8A)),
                      filled: true,
                      fillColor: Colors.white,
                      contentPadding: const EdgeInsets.symmetric(vertical: 0),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ),

                Expanded(
                  child: Row(
                    children: [
                      // Katalog Produk Berdasarkan Hasil Filter
                      Expanded(
                        flex: 2,
                        child: _filteredProduk.isEmpty 
                        ? const Center(child: Text("Produk tidak ditemukan"))
                        : GridView.builder(
                          padding: const EdgeInsets.all(20),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, childAspectRatio: 0.8, crossAxisSpacing: 15, mainAxisSpacing: 15
                          ),
                          itemCount: _filteredProduk.length,
                          itemBuilder: (context, index) => _buildModernProductCard(_filteredProduk[index], fmt),
                        ),
                      ),
                      // Keranjang
                      Expanded(
                        flex: 1, 
                        child: Container(
                          margin: const EdgeInsets.only(top: 20, right: 20, bottom: 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 10, offset: const Offset(0, 4))],
                          ),
                          child: _buildModernCart(fmt),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: accentColor,
        onPressed: () async {
          final hasil = await Navigator.push(context, MaterialPageRoute(builder: (_) => const TambahProdukScreen()));
          if (hasil == true) _muatData();
        },
        label: const Text("Tambah Produk", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
        icon: const Icon(Icons.add_shopping_cart, color: Colors.white),
      ),
    );
  }

  Widget _buildModernProductCard(Produk produk, NumberFormat fmt) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        int qtyDiKeranjang = cart.items[produk.id] ?? 0;
        int sisaStok = produk.stok - qtyDiKeranjang;
        
        bool isOutOfStock = sisaStok <= 0;
        bool isLowStock = sisaStok > 0 && sisaStok < 5;

        return Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: isOutOfStock ? Colors.red.withOpacity(0.3) : Colors.transparent,
              width: 1.5
            ),
            boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10, offset: const Offset(0, 4))],
          ),
          child: Stack(
            children: [
              if (isOutOfStock || isLowStock)
                Positioned(
                  top: 0, left: 0,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: isOutOfStock ? Colors.red : Colors.orange,
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(20),
                        bottomRight: Radius.circular(15)
                      )
                    ),
                    child: Text(
                      isOutOfStock ? "HABIS" : "STOK TIPIS",
                      style: const TextStyle(color: Colors.white, fontSize: 8, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              Positioned(
                right: 5, top: 5,
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.grey, size: 18),
                  onPressed: () => _hapusProdukPermanen(produk.id, produk.nama),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(15),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(color: isOutOfStock ? Colors.grey[100] : accentColor.withOpacity(0.1), shape: BoxShape.circle),
                      child: Icon(Icons.inventory_2_outlined, color: isOutOfStock ? Colors.grey : accentColor, size: 30),
                    ),
                    const SizedBox(height: 10),
                    Text(produk.nama, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13), textAlign: TextAlign.center, maxLines: 1, overflow: TextOverflow.ellipsis),
                    Text(fmt.format(produk.harga), style: TextStyle(color: Colors.grey[600], fontSize: 11)),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: isOutOfStock ? Colors.red[50] : (isLowStock ? Colors.orange[50] : Colors.green[50]), 
                        borderRadius: BorderRadius.circular(10)
                      ),
                      child: Text(
                        "Stok: $sisaStok", 
                        style: TextStyle(
                          fontSize: 10, 
                          fontWeight: FontWeight.bold, 
                          color: isOutOfStock ? Colors.red : (isLowStock ? Colors.orange[900] : Colors.green[900])
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: isOutOfStock ? Colors.grey[300] : primaryColor,
                          foregroundColor: Colors.white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: isOutOfStock ? null : () => cart.tambahProduk(produk),
                        child: Text(isOutOfStock ? "KOSONG" : "TAMBAH", style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildModernCart(NumberFormat fmt) {
    return Consumer<CartProvider>(
      builder: (context, cart, child) {
        return Column(
          children: [
            const Padding(
              padding: EdgeInsets.all(20),
              child: Row(
                children: [
                  Icon(Icons.shopping_bag_outlined, size: 20),
                  SizedBox(width: 10),
                  Text("Pesanan", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: cart.productsInCart.isEmpty
                  ? Center(child: Text("Kosong", style: TextStyle(color: Colors.grey[400])))
                  : ListView.separated(
                      padding: const EdgeInsets.all(15),
                      itemCount: cart.productsInCart.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final p = cart.productsInCart[index];
                        return Container(
                          decoration: BoxDecoration(color: backgroundColor, borderRadius: BorderRadius.circular(15)),
                          child: ListTile(
                            title: Text(p.nama, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
                            subtitle: Text("${cart.items[p.id]}x @ ${fmt.format(p.harga)}", style: const TextStyle(fontSize: 10)),
                            trailing: IconButton(icon: const Icon(Icons.delete_outline, color: Colors.redAccent), onPressed: () => cart.hapusItem(p)),
                          ),
                        );
                      },
                    ),
            ),
            Container(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text("Total", style: TextStyle(color: Colors.grey)),
                      Text(fmt.format(cart.totalHarga), style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: primaryColor)),
                    ],
                  ),
                  const SizedBox(height: 15),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(backgroundColor: Colors.green[600], foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15))),
                      onPressed: cart.totalHarga == 0 ? null : () => _showPayDialog(context, cart),
                      child: const Text("PROSES BAYAR", style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  void _showPayDialog(BuildContext context, CartProvider cart) {
    String metode = 'Tunai';
    final TextEditingController bayarCtrl = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) {
          final int? uang = int.tryParse(bayarCtrl.text);
          final bool isCukup = uang != null && uang >= cart.totalHarga;
          
          return AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
            title: const Center(child: Text("Pembayaran")),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text("Total: Rp ${cart.totalHarga}", style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: primaryColor)),
                  const SizedBox(height: 20),
                  DropdownButtonFormField<String>(
                    value: metode,
                    decoration: InputDecoration(labelText: "Metode", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    items: const [
                      DropdownMenuItem(value: 'Tunai', child: Text('Tunai')),
                      DropdownMenuItem(value: 'Transfer', child: Text('Transfer')),
                      DropdownMenuItem(value: 'QRIS', child: Text('QRIS')),
                    ],
                    onChanged: (v) => setState(() => metode = v!),
                  ),
                  const SizedBox(height: 20),
                  if (metode == 'Transfer')
                    Container(padding: const EdgeInsets.all(15), decoration: BoxDecoration(color: Colors.blue[50], borderRadius: BorderRadius.circular(15)),
                      child: const Column(children: [Text("BCA: 123-456-7890", style: TextStyle(fontWeight: FontWeight.bold)), Text("A/N: SANJAYA")])),
                  if (metode == 'QRIS')
                    const Column(children: [Icon(Icons.qr_code_scanner_rounded, size: 100), Text("SCAN UNTUK BAYAR", style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold))]),
                  const SizedBox(height: 20),
                  TextField(
                    controller: bayarCtrl,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(labelText: "Uang Bayar", prefixText: "Rp ", border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))),
                    onChanged: (_) => setState(() {}),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(onPressed: () => Navigator.pop(context), child: const Text("BATAL")),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: primaryColor, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
                onPressed: !isCukup ? null : () async {
                  final List<Produk> itemsNota = List<Produk>.from(cart.productsInCart);
                  final Map<String, int> qtyNota = Map<String, int>.from(cart.items);
                  final int totalNota = cart.totalHarga;
                  final int bayar = uang!;
                  await _updateStokDatabase(qtyNota);
                  await _supabase.from('transaksi').insert({'total_harga': totalNota, 'metode_pembayaran': metode, 'jumlah_bayar': bayar, 'kembalian': bayar - totalNota, 'tanggal': DateTime.now().toIso8601String()});
                  cart.clearCart();
                  if (!mounted) return;
                  Navigator.pop(context);
                  _muatData();
                  _hitungPemasukanHariIni();
                  _showReceipt(context, itemsNota, qtyNota, totalNota, bayar);
                },
                child: const Text("SELESAI", style: TextStyle(color: Colors.white)),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showReceipt(BuildContext context, List<Produk> items, Map<String, int> qty, int total, int bayar) {
    final fmt = NumberFormat.currency(locale: 'id', symbol: 'Rp ', decimalDigits: 0);
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Center(child: Text("TOKO SANJAYA", style: TextStyle(fontWeight: FontWeight.bold))),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text("Struk Belanja", style: TextStyle(fontSize: 10)),
            const Divider(),
            ...items.map((p) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween, 
                children: [
                  Text("${p.nama} x${qty[p.id]}", style: const TextStyle(fontSize: 12)), 
                  Text(fmt.format(p.harga * qty[p.id]!), style: const TextStyle(fontSize: 12))
                ]
              ),
            )),
            const Divider(),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("TOTAL"), Text(fmt.format(total), style: const TextStyle(fontWeight: FontWeight.bold))]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("BAYAR"), Text(fmt.format(bayar))]),
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text("KEMBALI", style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)), Text(fmt.format(bayar - total), style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold))]),
            const Divider(),
            const Text("Terima Kasih Atas Kunjungannya", style: TextStyle(fontSize: 10, fontStyle: FontStyle.italic)),
          ],
        ),
        actions: [Center(child: TextButton(onPressed: () => Navigator.pop(context), child: const Text("TUTUP")))],
      ),
    );
  }
}