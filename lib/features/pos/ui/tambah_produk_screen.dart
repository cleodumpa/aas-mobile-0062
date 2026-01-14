import 'package:flutter/material.dart';
import '../logic/produk_service.dart';

class TambahProdukScreen extends StatefulWidget {
  const TambahProdukScreen({super.key});

  @override
  State<TambahProdukScreen> createState() => _TambahProdukScreenState();
}

class _TambahProdukScreenState extends State<TambahProdukScreen> {
  final _namaController = TextEditingController();
  final _hargaController = TextEditingController();
  final _stokController = TextEditingController();
  final _service = ProdukService();

  void _simpan() async {
    await _service.tambahProduk(
      _namaController.text,
      int.parse(_hargaController.text),
      int.parse(_stokController.text),
    );
    if (!mounted) return;
    Navigator.pop(context, true); // Kembali dan beri tahu data berubah
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Tambah Produk Baru")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(controller: _namaController, decoration: const InputDecoration(labelText: "Nama Produk")),
            TextField(controller: _hargaController, decoration: const InputDecoration(labelText: "Harga"), keyboardType: TextInputType.number),
            TextField(controller: _stokController, decoration: const InputDecoration(labelText: "Stok"), keyboardType: TextInputType.number),
            const SizedBox(height: 20),
            ElevatedButton(onPressed: _simpan, child: const Text("SIMPAN PRODUK")),
          ],
        ),
      ),
    );
  }
}