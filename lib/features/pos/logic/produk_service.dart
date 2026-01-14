import 'package:supabase_flutter/supabase_flutter.dart';
import '../../../models/produk_model.dart';

class ProdukService {
  final _supabase = Supabase.instance.client;

  // Ambil semua daftar produk dari database
 Future<List<Produk>> fetchProduk() async {
  final response = await Supabase.instance.client
      .from('produk')
      .select();
  
  // Mengubah daftar Map dari Supabase menjadi Daftar Objek Produk
  return (response as List).map((data) => Produk.fromMap(data)).toList();
}

  // Tambah produk baru ke database
  Future<void> tambahProduk(String nama, int harga, int stok) async {
    await _supabase.from('produk').insert({
      'nama': nama,
      'harga': harga,
      'stok': stok,
    });
  }
}