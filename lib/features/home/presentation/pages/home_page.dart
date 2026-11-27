import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('SERAB SCAN', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1)),
      actions: [IconButton(onPressed: () => context.push('/profile'), icon: const CircleAvatar(radius: 15, child: Icon(Icons.person, size: 17)))]),
    bottomNavigationBar: _BottomNav(current: 0),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      const Text('KLASIFIKASI MUTU BERAS', style: TextStyle(color: AppTheme.blue, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 1)),
      const SizedBox(height: 8),
      const Text('Klasifikasi Mutu Beras', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
      const SizedBox(height: 6),
      const Text('Analisis morfologi dan tekstur bulir beras berdasarkan standar SNI.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 22),
      Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18), border: Border.all(color: const Color(0xFFE8ECF4))),
        child: Column(children: [
          Container(width: 52, height: 52, decoration: BoxDecoration(color: AppTheme.blue.withOpacity(.09), shape: BoxShape.circle), child: const Icon(Icons.camera_alt_outlined, color: AppTheme.blue)),
          const SizedBox(height: 10),
          const Text('Mulai Pemindaian Beras', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 5),
          const Text('Ambil foto sampel beras atau pilih gambar dari galeri untuk melakukan analisis klasifikasi.', textAlign: TextAlign.center, style: TextStyle(color: Colors.black54, fontSize: 12)),
          const SizedBox(height: 15),
          ElevatedButton.icon(onPressed: () => context.push('/scan'), icon: const Icon(Icons.camera_alt_outlined), label: const Text('Ambil Foto Sampel')),
          const SizedBox(height: 8),
          OutlinedButton.icon(onPressed: () => context.push('/scan'), icon: const Icon(Icons.photo_library_outlined), label: const Text('Unggah dari Galeri'), style: OutlinedButton.styleFrom(minimumSize: const Size.fromHeight(48))),
        ])),
      const SizedBox(height: 23),
      const Text('TOLAK UKUR MUTU (SNI 6128:2020)', style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold)),
      const SizedBox(height: 12),
      const _Benchmark(label: 'Bagus (Mutu I)', detail: 'Beras utuh > 85%', color: AppTheme.green, value: .85),
      const _Benchmark(label: 'Sedang (Mutu II)', detail: 'Beras utuh 15–25%', color: Colors.orange, value: .55),
      const _Benchmark(label: 'Kurang Baik (Mutu III)', detail: 'Beras utuh < 25%', color: Colors.redAccent, value: .25),
      const SizedBox(height: 20),
      Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [const Text('Analisis Terbaru', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), TextButton(onPressed: () => context.push('/history'), child: const Text('Lihat Semua'))]),
      const _RecentItem(name: 'Pandan Wangi Cianjur', result: 'Bagus', score: '88.4%'),
      const _RecentItem(name: 'Beras Ramos Bandung', result: 'Sedang', score: '74.3%'),
    ]),
  );
}
class _Benchmark extends StatelessWidget {
  final String label, detail; final Color color; final double value;
  const _Benchmark({required this.label, required this.detail, required this.color, required this.value});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Row(children: [Icon(Icons.circle, size: 8, color: color), const SizedBox(width: 8), Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13))), Text(detail, style: const TextStyle(color: Colors.black54, fontSize: 11))]),
    const SizedBox(height: 6), LinearProgressIndicator(value: value, minHeight: 5, color: color, backgroundColor: color.withOpacity(.12)),
  ]));
}
class _RecentItem extends StatelessWidget {
  final String name, result, score;
  const _RecentItem({required this.name, required this.result, required this.score});
  @override
  Widget build(BuildContext context) => Card(color: Colors.white, elevation: 0, child: ListTile(
    leading: Container(width: 42, height: 42, decoration: BoxDecoration(color: const Color(0xFFECE7D9), borderRadius: BorderRadius.circular(10)), child: const Icon(Icons.grain, color: Colors.brown)),
    title: Text(name, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
    subtitle: Text('Sampel terbaru • $score bulir utuh'),
    trailing: Text(result, style: const TextStyle(color: AppTheme.green, fontWeight: FontWeight.bold)),
  ));
}
class _BottomNav extends StatelessWidget {
  final int current;
  const _BottomNav({required this.current});
  @override
  Widget build(BuildContext context) => NavigationBar(selectedIndex: current, onDestinationSelected: (i) {
    if (i == 0) context.go('/home'); if (i == 1) context.go('/history'); if (i == 2) context.go('/profile');
  }, destinations: const [
    NavigationDestination(icon: Icon(Icons.home_outlined), label: 'Beranda'),
    NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
    NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
  ]);
}
