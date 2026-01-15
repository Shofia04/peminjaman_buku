import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final client = Supabase.instance.client;

  Future<List<Map<String, dynamic>>> getRentalBuku({String? status}) async {
    var query = client.from('rental_buku').select();

    if (status != null) {
      query = query.eq('status', status);
    }

    final result = await query.order('id', ascending: false);
    return List<Map<String, dynamic>>.from(result);
  }
}
