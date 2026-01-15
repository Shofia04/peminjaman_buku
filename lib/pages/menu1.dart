import 'package:flutter/material.dart';
import '../models/rental_buku_model.dart';
import '../services/supabase_service.dart';

class Menu1 extends StatefulWidget {
  const Menu1({super.key});

  @override
  State<Menu1> createState() => _Menu1DipinjamPageState();
}

class _Menu1DipinjamPageState extends State<Menu1> {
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

    final result = await service.getRentalBuku(status: 'Dipinjam');
    final list = result.map((e) => RentalBuku.fromMap(e)).toList();

    if (!mounted) return;
    setState(() {
      data = list;
      loading = false;
    });
  }

  Future<void> kembalikanBuku(RentalBuku buku) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Kembalikan Buku'),
        content: Text(
          'Yakin buku "${buku.judulBuku}" sudah dikembalikan?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ya'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await service.updateStatus(
        buku.id,
        'Dikembalikan',
        tanggalKembali: DateTime.now(),
      );
      loadData();
    }
  }

  Future<void> hapusBuku(RentalBuku buku) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Hapus Data'),
        content: Text(
          'Yakin ingin menghapus buku "${buku.judulBuku}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await service.deleteRentalBuku(buku.id);
      loadData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Buku Dipinjam')),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : data.isEmpty
              ? const Center(child: Text('Tidak ada buku dipinjam'))
              : ListView.builder(
                  itemCount: data.length,
                  itemBuilder: (context, index) {
                    final item = data[index];
                    return Card(
                      child: ListTile(
                        leading: const Icon(Icons.book),
                        title: Text(item.judulBuku),
                        subtitle:
                            Text('Peminjam: ${item.namaPeminjam}'),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit),
                              tooltip: 'Kembalikan',
                              onPressed: () => kembalikanBuku(item),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                              ),
                              tooltip: 'Hapus',
                              onPressed: () => hapusBuku(item),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
    );
  }
}
