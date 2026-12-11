import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/theme/app_theme.dart';

class SplashPage extends StatefulWidget {
  const SplashPage({super.key});
  @override
  State<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends State<SplashPage> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  Future<void> _next() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (!mounted) return;
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    context.go(
        prefs.getBool('onboarding_seen') == true ? '/login' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Center(
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(
              width: 76,
              height: 76,
              decoration: BoxDecoration(
                  color: AppTheme.blue.withValues(alpha: .1),
                  shape: BoxShape.circle),
              child: const Icon(Icons.grain, color: AppTheme.blue, size: 38)),
          const SizedBox(height: 18),
          const Text('Rice Quality',
              style: TextStyle(fontSize: 25, fontWeight: FontWeight.bold)),
          const SizedBox(height: 5),
          const Text('Sareb Scanner',
              style: TextStyle(
                  color: AppTheme.blue,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2)),
          const SizedBox(height: 12),
          const Text('Analisis kualitas beras dengan teknologi cerdas.',
              style: TextStyle(color: Colors.grey)),
          const SizedBox(height: 50),
          const CircularProgressIndicator(),
          const SizedBox(height: 12),
          const Text('Menginisialisasi aplikasi...',
              style: TextStyle(color: Colors.grey)),
        ])),
      );
}

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});
  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  int index = 0;
  final pages = const [
    (
      'Kenali Kualitas Beras',
      'Identifikasi kualitas beras melalui gambar dengan teknologi pengolahan citra dan machine learning.',
      Icons.rice_bowl_outlined
    ),
    (
      'Analisis Lebih Praktis',
      'Ambil atau unggah foto beras untuk mendapatkan hasil klasifikasi secara otomatis.',
      Icons.center_focus_strong
    ),
    (
      'Hasil yang Mudah Dipahami',
      'Lihat hasil klasifikasi mutu beras dalam kategori Bagus, Sedang, dan Kurang Baik.',
      Icons.analytics_outlined
    ),
  ];
  Future<void> _finish() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('onboarding_seen', true);
    if (mounted) context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final item = pages[index];
    return Scaffold(
      body: SafeArea(
          child: Padding(
              padding: const EdgeInsets.all(25),
              child: Column(
                children: [
                  Align(
                      alignment: Alignment.centerRight,
                      child: TextButton(
                          onPressed: _finish, child: const Text('Lewati'))),
                  const Spacer(),
                  Container(
                      width: 230,
                      height: 230,
                      decoration: BoxDecoration(
                          color: AppTheme.blue.withValues(alpha: .08),
                          borderRadius: BorderRadius.circular(28)),
                      child: Icon(item.$3, size: 100, color: AppTheme.blue)),
                  const SizedBox(height: 35),
                  Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(
                          3,
                          (i) => AnimatedContainer(
                              duration: const Duration(milliseconds: 200),
                              margin: const EdgeInsets.all(3),
                              width: i == index ? 24 : 8,
                              height: 8,
                              decoration: BoxDecoration(
                                  color: i == index
                                      ? AppTheme.blue
                                      : Theme.of(context)
                                          .colorScheme
                                          .outlineVariant,
                                  borderRadius: BorderRadius.circular(8))))),
                  const SizedBox(height: 25),
                  Text(item.$1,
                      style: const TextStyle(
                          fontSize: 23, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Text(item.$2,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                        height: 1.5,
                      )),
                  const Spacer(),
                  ElevatedButton(
                      onPressed:
                          index == 2 ? _finish : () => setState(() => index++),
                      child: Text(
                          index == 2 ? 'Mulai Sekarang  →' : 'Lanjutkan  →')),
                  const SizedBox(height: 15),
                ],
              ))),
    );
  }
}
