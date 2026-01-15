import 'package:flutter/material.dart';
import '../models/rental_buku_model.dart';
import '../services/supabase_service.dart';

class Menu2 extends StatefulWidget {
  const Menu2({super.key});

  @override
  State<Menu2> createState() =>
      _Menu2DikembalikanPageState();
}

class _Menu2DikembalikanPageState
    extends State<Menu2> {
  final SupabaseService service = SupabaseService();
  List<RentalBuku> data = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() => loading = true);
    final result =
        await service.getRentalBuku(status: 'Dikembalikan');
    final list = result.map((e) => RentalBuku.fromMap(e)).toList();

    if (!mounted) return;
    setState(() {
      data = list;
      loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buku Dikembalikan')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data.isEmpty
              ? const Center(
                  child: Text('Belum ada buku dikembalikan'),
                )
              : ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];
                    return Card(
                      child: ListTile(
                        leading:
                            const Icon(Icons.assignment_turned_in),
                        title: Text(item.judulBuku),
                        subtitle:
                            Text('Peminjam: ${item.namaPeminjam}'),
                      ),
                    );
                  },
                ),
    );
  }
}
