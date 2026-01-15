import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/rental_buku_model.dart';
import '../services/supabase_service.dart';

import 'menu1.dart';
import 'menu2.dart';
import 'login_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final SupabaseService service = SupabaseService();
  List<RentalBuku> data = [];
  bool loading = true;

  final TextEditingController judulController = TextEditingController();
  final TextEditingController namaController = TextEditingController();

  DateTime? selectedPinjam;
  DateTime? selectedKembali;

  @override
  void initState() {
    super.initState();
    loadData();
  }

  @override
  void dispose() {
    judulController.dispose();
    namaController.dispose();
    super.dispose();
  }

  // ======================
  // LOAD DATA
  // ======================
  Future<void> loadData() async {
    setState(() => loading = true);
    final result = await service.getRentalBuku();
    final list = result.map((e) => RentalBuku.fromMap(e)).toList();

    if (!mounted) return;
    setState(() {
      data = list;
      loading = false;
    });
  }

  int countStatus(String status) {
    return data.where((e) => e.status == status).length;
  }

  // ======================
  // DATE PICKER
  // ======================
  Future<void> pickDate(bool isPinjam) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      setState(() {
        if (isPinjam) {
          selectedPinjam = picked;
          selectedKembali = picked.add(const Duration(days: 7));
        } else {
          selectedKembali = picked;
        }
      });
    }
  }

  // ======================
  // TAMBAH DATA
  // ======================
  Future<void> addRentalBuku() async {
    judulController.clear();
    namaController.clear();
    selectedPinjam = DateTime.now();
    selectedKembali = selectedPinjam!.add(const Duration(days: 7));

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        title: const Text(
          'Tambah Buku Dipinjam',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: judulController,
                decoration: InputDecoration(
                  labelText: 'Judul Buku',
                  prefixIcon: const Icon(Icons.book),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: namaController,
                decoration: InputDecoration(
                  labelText: 'Nama Peminjam',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ListTile(
                tileColor: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: const Text('Tanggal Pinjam'),
                subtitle: Text(formatTanggal(selectedPinjam!)),
                trailing: const Icon(Icons.date_range),
                onTap: () => pickDate(true),
              ),
              const SizedBox(height: 8),
              ListTile(
                tileColor: Colors.grey.shade100,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                title: const Text('Tanggal Kembali'),
                subtitle: Text(formatTanggal(selectedKembali!)),
                trailing: const Icon(Icons.date_range),
                onTap: () => pickDate(false),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            onPressed: () async {
              await service.addRentalBuku({
                'judul_buku': judulController.text.trim(),
                'nama_peminjam': namaController.text.trim(),
                'status': 'Dipinjam',
                'tanggal_pinjam':
                    selectedPinjam!.toIso8601String().split('T')[0],
                'tanggal_kembali':
                    selectedKembali!.toIso8601String().split('T')[0],
              });

              if (!mounted) return;
              Navigator.pop(context);
              loadData();
            },
            child: const Text('Tambah'),
          ),
        ],
      ),
    );
  }

  // ======================
  // HISTORY
  // ======================
  List<RentalBuku> get history {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);

    return data.where((e) {
      final diff = e.tanggalKembali.difference(todayDate).inDays;

      if (e.status == 'Dikembalikan') return true;
      if (e.tanggalPinjam == todayDate) return true;
      if (diff <= 1 && e.status == 'Dipinjam') return true;

      return false;
    }).toList();
  }

  String getLabel(RentalBuku e) {
    final today = DateTime.now();
    final todayDate = DateTime(today.year, today.month, today.day);
    final diff = e.tanggalKembali.difference(todayDate).inDays;

    if (e.status == 'Dikembalikan') return 'DIKEMBALIKAN';
    if (e.tanggalPinjam == todayDate) return 'BARU';
    if (diff == 1) return 'HAMPIR JATUH TEMPO';
    if (diff < 0) return 'TELAT';
    return '';
  }

  Color getColor(String label) {
    switch (label) {
      case 'TELAT':
        return Colors.red;
      case 'HAMPIR JATUH TEMPO':
        return Colors.orange;
      case 'DIKEMBALIKAN':
        return Colors.blue;
      default:
        return Colors.green;
    }
  }

  String formatTanggal(DateTime d) => '${d.day}-${d.month}-${d.year}';

  // ======================
  // DASHBOARD CARD
  // ======================
  Widget dashboardCard({
    required String title,
    required IconData icon,
    required int count,
    required Color color,
    VoidCallback? onTap,
  }) {
    return Expanded(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: color,
                child: Icon(icon, color: Colors.white),
              ),
              const SizedBox(height: 12),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              Text(
                count.toString(),
                style: const TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // ======================
  // UI
  // ======================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Peminjaman Buku'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (_) => AlertDialog(
                  title: const Text('Logout'),
                  content: const Text('Yakin ingin logout?'),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context, false),
                      child: const Text('Batal'),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context, true),
                      child: const Text('Logout'),
                    ),
                  ],
                ),
              );

              if (confirm == true) {
                await Supabase.instance.client.auth.signOut();
                if (!mounted) return;

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(builder: (_) => const LoginPage()),
                  (route) => false,
                );
              }
            },
          ),
        ],
      ),
      body: loading
          ? const Center(child: CircularProgressIndicator())
          : Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      dashboardCard(
                        title: 'Dipinjam',
                        icon: Icons.book,
                        count: countStatus('Dipinjam'),
                        color: Colors.orange,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const Menu1()),
                          ).then((_) => loadData());
                        },
                      ),
                      const SizedBox(width: 12),
                      dashboardCard(
                        title: 'Dikembalikan',
                        icon: Icons.assignment_turned_in,
                        count: countStatus('Dikembalikan'),
                        color: Colors.green,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (_) => const Menu2()),
                          ).then((_) => loadData());
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      dashboardCard(
                        title: 'Total Transaksi',
                        icon: Icons.list,
                        count: data.length,
                        color: Colors.blue,
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Riwayat Peminjaman',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                  Expanded(
                    child: ListView.builder(
                      itemCount: history.length,
                      itemBuilder: (context, i) {
                        final item = history[i];
                        final label = getLabel(item);

                        return Card(
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: getColor(label),
                              child: const Icon(Icons.book, color: Colors.white),
                            ),
                            title: Text(
                              item.judulBuku,
                              style:
                                  const TextStyle(fontWeight: FontWeight.w600),
                            ),
                            subtitle: Text(
                              '${item.namaPeminjam}\n'
                              'Kembali: ${formatTanggal(item.tanggalKembali)}',
                            ),
                            trailing: Chip(
                              label: Text(label),
                              backgroundColor:
                                  getColor(label).withOpacity(0.15),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: addRentalBuku,
        icon: const Icon(Icons.add),
        label: const Text('Tambah'),
      ),
    );
  }
}
