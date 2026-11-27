import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_theme.dart';

class BatchPage extends StatefulWidget {
  const BatchPage({super.key});
  @override
  State<BatchPage> createState() => _BatchPageState();
}
class _BatchPageState extends State<BatchPage> {
  final samples = <String>[];
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Analisis Batch')),
    body: Padding(padding: const EdgeInsets.all(20), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Text('Analisis beberapa sampel sekaligus', style: TextStyle(fontSize: 21, fontWeight: FontWeight.bold)),
      const SizedBox(height: 8),
      const Text('Pilih beberapa gambar beras untuk diproses dalam satu permintaan batch.', style: TextStyle(color: Colors.black54)),
      const SizedBox(height: 18),
      Container(padding: const EdgeInsets.all(20), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)), child: Column(children: [
        const Icon(Icons.collections_outlined, size: 48, color: AppTheme.blue),
        const SizedBox(height: 10),
        Text('${samples.length} sampel dipilih'),
        const SizedBox(height: 10),
        OutlinedButton.icon(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Hubungkan pemilih multi-gambar untuk mengaktifkan fitur ini.'))), icon: const Icon(Icons.add_photo_alternate_outlined), label: const Text('Pilih Gambar')),
      ])),
      const Spacer(),
      ElevatedButton(onPressed: samples.isEmpty ? null : () => context.go('/analysis'), child: const Text('Mulai Batch')),
    ])),
  );
}
