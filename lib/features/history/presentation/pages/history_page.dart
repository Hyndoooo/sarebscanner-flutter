import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/app_theme.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  String filter = 'Semua';

  final search = TextEditingController();

  final records = const [
    ('Pandan Wangi Cianjur', 'Bagus', '88.4%', '20 Mei 2026'),
    ('Beras Ramos Bandung', 'Sedang', '74.3%', '18 Mei 2026'),
    ('Beras Ketan Putih', 'Bagus', '90.0%', '16 Mei 2026'),
    ('Penggilingan Padi Jaya', 'Kurang Baik', '21.5%', '14 Mei 2026'),
  ];

  @override
  void dispose() {
    search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final shown = records.where((r) {
      final matchesFilter = filter == 'Semua' || r.$2 == filter;
      final matchesSearch =
          r.$1.toLowerCase().contains(search.text.toLowerCase());

      return matchesFilter && matchesSearch;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Analisis'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          const Text(
            'Total 128 catatan pengujian mutu beras',
            style: TextStyle(color: Colors.black54),
          ),
          const SizedBox(height: 15),
          TextField(
            controller: search,
            onChanged: (_) => setState(() {}),
            decoration: const InputDecoration(
              prefixIcon: Icon(Icons.search),
              hintText: 'Cari sampel atau tanggal...',
            ),
          ),
          const SizedBox(height: 13),
          Wrap(
            spacing: 8,
            children: ['Semua', 'Bagus', 'Sedang', 'Kurang Baik']
                .map(
                  (f) => ChoiceChip(
                    label: Text(f),
                    selected: filter == f,
                    onSelected: (_) {
                      setState(() {
                        filter = f;
                      });
                    },
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 15),
          Text(
            '${shown.length} PENGUJIAN TERBARU',
            style: const TextStyle(
              fontSize: 10,
              color: Colors.black54,
              fontWeight: FontWeight.bold,
            ),
          ),
          ...shown.map(
            (r) => Card(
              color: Colors.white,
              elevation: 0,
              child: ListTile(
                leading: Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: const Color(0xFFECE7D9),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.grain,
                    color: Colors.brown,
                  ),
                ),
                title: Text(
                  r.$1,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                subtitle: Text(
                  '${r.$4} • ${r.$3} bulir utuh',
                  style: const TextStyle(fontSize: 11),
                ),
                trailing: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      r.$2,
                      style: TextStyle(
                        color: r.$2 == 'Bagus' ? AppTheme.green : Colors.orange,
                        fontWeight: FontWeight.bold,
                        fontSize: 11,
                      ),
                    ),
                    const Icon(
                      Icons.chevron_right,
                      size: 18,
                    ),
                  ],
                ),
                onTap: () => context.push('/result'),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFEEF3FF),
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Rata-rata Kualitas Bulan Ini',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                SizedBox(height: 5),
                Text(
                  '83.1% Bulir Padi Utuh',
                  style: TextStyle(
                    color: AppTheme.blue,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          OutlinedButton.icon(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text(
                    'Ekspor CSV/PDF perlu dihubungkan ke service ekspor.',
                  ),
                ),
              );
            },
            icon: const Icon(Icons.download_outlined),
            label: const Text('Unduh Rekap Bulanan (CSV/PDF)'),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: 1,
        onDestinationSelected: (i) {
          if (i == 0) context.go('/home');
          if (i == 2) context.go('/profile');
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.history),
            label: 'Riwayat',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      ),
    );
  }
}
