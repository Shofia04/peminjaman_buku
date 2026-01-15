class RentalBuku {
  final String id; // UUID
  final String judulBuku;
  final String namaPeminjam;
  final String status;
  final DateTime tanggalPinjam;
  final DateTime tanggalKembali;

  RentalBuku({
    required this.id,
    required this.judulBuku,
    required this.namaPeminjam,
    required this.status,
    required this.tanggalPinjam,
    required this.tanggalKembali,
  });

  /// ======================
  /// FROM SUPABASE
  /// ======================
  factory RentalBuku.fromMap(Map<String, dynamic> map) {
    return RentalBuku(
      id: map['id'] as String,
      judulBuku: map['judul_buku'] as String,
      namaPeminjam: map['nama_peminjam'] as String,
      status: map['status'] as String,
      tanggalPinjam: DateTime.parse(map['tanggal_pinjam']),
      tanggalKembali: DateTime.parse(map['tanggal_kembali']),
    );
  }

  /// ======================
  /// TO SUPABASE
  /// ======================
  Map<String, dynamic> toMap() {
    return {
      'judul_buku': judulBuku,
      'nama_peminjam': namaPeminjam,
      'status': status,
      // Kirim format DATE (YYYY-MM-DD)
      'tanggal_pinjam': _toDateString(tanggalPinjam),
      'tanggal_kembali': _toDateString(tanggalKembali),
    };
  }

  /// ======================
  /// HELPER
  /// ======================
  static String _toDateString(DateTime date) {
    return DateTime(date.year, date.month, date.day)
        .toIso8601String()
        .split('T')[0];
  }
}
