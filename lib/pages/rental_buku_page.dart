import 'package:flutter/material.dart';
import '../models/rental_buku_model.dart';
import '../services/supabase_service.dart';

class RentalBukuPage extends StatefulWidget {
  const RentalBukuPage({super.key});

  @override
  State<RentalBukuPage> createState() => _RentalBukuPageState();
}

class _RentalBukuPageState extends State<RentalBukuPage> {
  final service = SupabaseService();

  List<RentalBuku> data = [];
  bool isLoading = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  Future<void> loadData() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await service.getRentalBuku();
      setState(() {
        data = result.map((e) => RentalBuku.fromMap(e)).toList();
      });
    } catch (e) {
      setState(() {
        errorMessage = 'Gagal mengambil data';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Peminjaman Buku')),
      body: RefreshIndicator(
        onRefresh: loadData,
        child: Builder(
          builder: (context) {
            if (isLoading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            if (errorMessage != null) {
              return Center(
                child: Text(errorMessage!),
              );
            }

            if (data.isEmpty) {
              return const Center(
                child: Text('Data peminjaman buku masih kosong'),
              );
            }

            return ListView.builder(
              itemCount: data.length,
              itemBuilder: (context, index) {
                final item = data[index];
                return ListTile(
                  title: Text(item.judulBuku),
                  subtitle: Text(item.namaPeminjam),
                  trailing: Text(item.status),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
