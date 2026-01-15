import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final client = Supabase.instance.client;

  // 🔹 Ambil data rental buku
  Future<List<Map<String, dynamic>>> getRentalBuku({String? status}) async {
    var query = client.from('rental_buku').select();

    if (status != null && status != 'Total Transaksi') {
      query = query.eq('status', status);
    }

    final result = await query.order('created_at', ascending: false);
    return List<Map<String, dynamic>>.from(result);
  }

  // 🔹 Tambah data rental buku
  Future<void> addRentalBuku(Map<String, dynamic> data) async {
    await client.from('rental_buku').insert([data]);
  }

  // 🔹 Update status buku
  Future<void> updateStatus(
    String id,
    String newStatus, {
    DateTime? tanggalKembali,
  }) async {
    await client.from('rental_buku').update({
      'status': newStatus,
      'tanggal_kembali': tanggalKembali?.toIso8601String(),
    }).eq('id', id);
  }

  // 🔥 TAMBAHAN: Hapus data rental buku
  Future<void> deleteRentalBuku(String id) async {
    await client
        .from('rental_buku')
        .delete()
        .eq('id', id);
  }
}
