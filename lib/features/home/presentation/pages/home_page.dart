import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_constants.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/grade_colors.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../../analysis/domain/entities/grade_label.dart';
import '../../../analysis/presentation/widgets/auth_network_image.dart';
import '../bloc/home_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HomeBloc>()..add(const HomeStarted()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  // Halaman beranda tetap hidup di bawah halaman scan, jadi daftar
  // dimuat ulang setelah pengguna kembali.
  Future<void> _open(BuildContext context, String route) async {
    final bloc = context.read<HomeBloc>();
    await context.push(route);
    if (!bloc.isClosed) bloc.add(const HomeRefreshed());
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'SAREB SCANNER',
          style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 1),
        ),
        actions: [
          IconButton(
            onPressed: () => context.push('/profile'),
            icon: const CircleAvatar(
              radius: 15,
              child: Icon(Icons.person, size: 17),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const _BottomNav(current: 0),
      body: RefreshIndicator(
        onRefresh: () async {
          final bloc = context.read<HomeBloc>();
          bloc.add(const HomeRefreshed());
          await bloc.stream
              .firstWhere((s) => s.status != HomeStatus.loading)
              .timeout(const Duration(seconds: 30),
                  onTimeout: () => bloc.state);
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          children: [
            const Text(
              'KLASIFIKASI MUTU BERAS',
              style: TextStyle(
                color: AppTheme.blue,
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Klasifikasi Mutu Beras',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Analisis morfologi dan tekstur bulir beras berdasarkan standar SNI.',
              style: TextStyle(color: colors.onSurfaceVariant),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.outlineVariant),
              ),
              child: Column(
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      color: AppTheme.blue.withValues(alpha: .09),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.camera_alt_outlined,
                      color: AppTheme.blue,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Mulai Pemindaian Beras',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Ambil foto sampel beras atau pilih gambar dari galeri untuk melakukan analisis klasifikasi.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: colors.onSurfaceVariant,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () => _open(context, '/scan'),
                    icon: const Icon(Icons.camera_alt_outlined),
                    label: const Text('Ambil Foto Sampel'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: () => _open(context, '/scan'),
                    icon: const Icon(Icons.photo_library_outlined),
                    label: const Text('Unggah dari Galeri'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 23),
            const Text(
              'TOLAK UKUR MUTU (SNI 6128:2020)',
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            // Angka diambil dari AppConstants; "patah" mengikuti nama
            // konstantanya (mediumBroken*, poorBrokenMin).
            _Benchmark(
              label: 'Bagus (Mutu I)',
              detail: 'Beras utuh > ${AppConstants.goodWholeMin.toInt()}%',
              color: AppTheme.green,
              value: .85,
            ),
            _Benchmark(
              label: 'Sedang (Mutu II)',
              detail: 'Beras patah '
                  '${AppConstants.mediumBrokenMin.toInt()}–'
                  '${AppConstants.mediumBrokenMax.toInt()}%',
              color: Colors.orange,
              value: .55,
            ),
            _Benchmark(
              label: 'Kurang Baik (Mutu III)',
              detail: 'Beras patah > ${AppConstants.poorBrokenMin.toInt()}%',
              color: Colors.redAccent,
              value: .25,
            ),
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Analisis Terbaru',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
                ),
                TextButton(
                  onPressed: () => context.push('/history'),
                  child: const Text('Lihat Semua'),
                ),
              ],
            ),
            const _RecentSection(),
          ],
        ),
      ),
    );
  }
}

class _RecentSection extends StatelessWidget {
  const _RecentSection();

  @override
  Widget build(BuildContext context) {
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return BlocBuilder<HomeBloc, HomeState>(
      builder: (context, state) {
        if (state.recent.isEmpty &&
            (state.status == HomeStatus.initial ||
                state.status == HomeStatus.loading)) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (state.recent.isEmpty && state.status == HomeStatus.failure) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Column(
              children: [
                Text(
                  state.message ?? 'Analisis terbaru gagal dimuat.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: secondary),
                ),
                const SizedBox(height: 8),
                OutlinedButton(
                  onPressed: () =>
                      context.read<HomeBloc>().add(const HomeRefreshed()),
                  child: const Text('Coba Lagi'),
                ),
              ],
            ),
          );
        }

        if (state.recent.isEmpty) {
          return Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Text(
              'Belum ada analisis. Mulai pemindaian pertama Anda.',
              textAlign: TextAlign.center,
              style: TextStyle(color: secondary),
            ),
          );
        }

        return Column(
          children: [
            for (final analysis in state.recent)
              _RecentItem(analysis: analysis),
          ],
        );
      },
    );
  }
}

class _Benchmark extends StatelessWidget {
  final String label, detail;
  final Color color;
  final double value;

  const _Benchmark({
    required this.label,
    required this.detail,
    required this.color,
    required this.value,
  });

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.circle, size: 8, color: color),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    label,
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ),
                Text(
                  detail,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            LinearProgressIndicator(
              value: value,
              minHeight: 5,
              color: color,
              backgroundColor: color.withValues(alpha: .12),
            ),
          ],
        ),
      );
}

class _RecentItem extends StatelessWidget {
  final Analysis analysis;

  const _RecentItem({required this.analysis});

  @override
  Widget build(BuildContext context) {
    final grade = analysis.grade;
    final thumbnail =
        analysis.images['enhanced'] ?? analysis.images['original'];
    final confidence = analysis.confidence;

    return Card(
      elevation: 0,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 42,
            height: 42,
            child: thumbnail == null
                ? Container(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.grain, color: Colors.brown),
                  )
                : AuthNetworkImage(
                    url: thumbnail,
                    width: 42,
                    height: 42,
                    cacheWidth: 126,
                  ),
          ),
        ),
        title: Text(
          analysis.sampleCode,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
        ),
        subtitle: Text(
          [
            _formatDate(analysis.createdAt),
            if (confidence != null)
              'keyakinan ${confidence.toStringAsFixed(1)}%',
          ].join(' • '),
          style: const TextStyle(fontSize: 11),
        ),
        trailing: Text(
          grade?.label ?? '-',
          style: TextStyle(
            color: grade == null ? Colors.grey : gradeColor(grade),
            fontWeight: FontWeight.bold,
          ),
        ),
        onTap: () => context.push('/result', extra: analysis),
      ),
    );
  }
}

class _BottomNav extends StatelessWidget {
  final int current;

  const _BottomNav({required this.current});

  @override
  Widget build(BuildContext context) => NavigationBar(
        selectedIndex: current,
        onDestinationSelected: (i) {
          if (i == 0) context.go('/home');
          if (i == 1) context.go('/history');
          if (i == 2) context.go('/profile');
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            label: 'Beranda',
          ),
          NavigationDestination(icon: Icon(Icons.history), label: 'Riwayat'),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            label: 'Profil',
          ),
        ],
      );
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'Mei',
  'Jun',
  'Jul',
  'Agu',
  'Sep',
  'Okt',
  'Nov',
  'Des',
];

String _formatDate(DateTime value) {
  final d = value.toLocal();

  String two(int n) => n.toString().padLeft(2, '0');

  return '${d.day} ${_months[d.month - 1]} ${d.year}, '
      '${two(d.hour)}:${two(d.minute)}';
}
