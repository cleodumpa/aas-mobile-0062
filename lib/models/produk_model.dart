class Produk {
  final String id;
  final String nama;
  final int harga;
  final int stok;
  final String? fotoUrl;

  Produk({
    required this.id,
    required this.nama,
    required this.harga,
    required this.stok,
    this.fotoUrl,
  });

  // Pastikan kunci 'nama' sesuai dengan nama kolom di tabel Supabase kamu
  factory Produk.fromMap(Map<String, dynamic> map) {
    return Produk(
      id: map['id']?.toString() ?? '',
      nama: map['nama'] ?? 'Tanpa Nama',
      harga: (map['harga'] ?? 0) as int,
      stok: (map['stok'] ?? 0) as int,
      fotoUrl: map['foto_url'],
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'nama': nama,
      'harga': harga,
      'stok': stok,
      'foto_url': fotoUrl,
    };
  }
}