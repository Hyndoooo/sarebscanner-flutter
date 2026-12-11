import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../core/theme/app_theme.dart';

class ScanPage extends StatefulWidget {
  const ScanPage({super.key});
  @override
  State<ScanPage> createState() => _ScanPageState();
}
class _ScanPageState extends State<ScanPage> {
  final picker = ImagePicker();
  File? image;
  Future<void> _pick(ImageSource source) async {
    final picked = await picker.pickImage(source: source, imageQuality: 90);
    if (picked != null && mounted) setState(() => image = File(picked.path));
  }
  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Sesi Pindai')),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Row(children: [const Text('SENSOR AKTIF', style: TextStyle(color: AppTheme.green, fontWeight: FontWeight.bold, fontSize: 11)), const Spacer(), TextButton(onPressed: () => context.push('/batch'), child: const Text('Mode Batch'))]),
      Container(height: 340, clipBehavior: Clip.antiAlias, decoration: BoxDecoration(color: const Color(0xFF202631), borderRadius: BorderRadius.circular(20)),
        child: image == null
          ? Stack(fit: StackFit.expand, children: [
              const Center(child: Icon(Icons.grain, color: Colors.white70, size: 90)),
              Positioned(left: 15, top: 15, child: _tag('SENSOR AKTIF')),
              Positioned(right: 15, bottom: 15, child: _tag('AREA PEMINDAIAN')),
              Center(child: Container(width: 230, height: 230, decoration: BoxDecoration(border: Border.all(color: Colors.white70, width: 1.5), borderRadius: BorderRadius.circular(14)))),
            ])
          : Image.file(image!, fit: BoxFit.cover, width: double.infinity)),
      const SizedBox(height: 17),
      const Text('Protokol Akuisisi Citra', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
      const SizedBox(height: 10),
      const _Instruction(number: '01', text: 'Letakkan 30–50 butir beras di atas latar putih.'),
      const _Instruction(number: '02', text: 'Pastikan sebaran bulir tidak saling menumpuk.'),
      const _Instruction(number: '03', text: 'Pastikan pencahayaan merata dan gambar tidak blur.'),
      const SizedBox(height: 18),
      Row(children: [
        Expanded(child: OutlinedButton.icon(onPressed: () => _pick(ImageSource.gallery), icon: const Icon(Icons.photo_library_outlined), label: const Text('Galeri'))),
        const SizedBox(width: 10),
        Expanded(child: ElevatedButton.icon(onPressed: () => _pick(ImageSource.camera), icon: const Icon(Icons.camera_alt), label: const Text('Kamera'))),
      ]),
      if (image != null) ...[
        const SizedBox(height: 10),
        ElevatedButton(onPressed: () => context.push('/analysis', extra: image), child: const Text('Mulai Analisis')),
      ],
    ]),
  );
}
Widget _tag(String text) => Container(padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6), decoration: BoxDecoration(color: Colors.black54, borderRadius: BorderRadius.circular(6)), child: Text(text, style: const TextStyle(color: Colors.white, fontSize: 9)));
class _Instruction extends StatelessWidget {
  final String number, text;
  const _Instruction({required this.number, required this.text});
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [
    CircleAvatar(radius: 13, backgroundColor: AppTheme.blue.withValues(alpha: .1), child: Text(number, style: const TextStyle(color: AppTheme.blue, fontSize: 10, fontWeight: FontWeight.bold))),
    const SizedBox(width: 10), Expanded(child: Text(text, style: const TextStyle(fontSize: 12))),
  ]));
}
