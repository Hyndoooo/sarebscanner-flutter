import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/grade_colors.dart';
import '../../../analysis/domain/entities/analysis.dart';
import '../../../analysis/domain/entities/grade_label.dart';
import '../../../analysis/presentation/widgets/auth_network_image.dart';
import '../../domain/entities/history_summary.dart';
import '../bloc/history_bloc.dart';
import 'export_preview_pages.dart';

class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<HistoryBloc>()..add(const HistoryStarted()),
      child: const _HistoryView(),
    );
  }
}

class _HistoryView extends StatefulWidget {
  const _HistoryView();

  @override
  State<_HistoryView> createState() => _HistoryViewState();
}

class _HistoryViewState extends State<_HistoryView> {
  final _search = TextEditingController();
  final _scroll = ScrollController();

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;

    final position = _scroll.position;

    if (position.pixels >= position.maxScrollExtent - 240) {
      context.read<HistoryBloc>().add(const HistoryLoadMore());
    }
  }

  Future<void> _refresh() async {
    final bloc = context.read<HistoryBloc>();

    bloc.add(const HistoryRefreshed());

    await bloc.stream
        .firstWhere((s) => s.status != HistoryStatus.loading)
        .timeout(const Duration(seconds: 30), onTimeout: () => bloc.state);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Analisis')),
      body: BlocConsumer<HistoryBloc, HistoryState>(
        // Galat saat daftar sudah terisi (refresh / muat halaman berikutnya)
        // ditampilkan sebagai snackbar; daftar kosong punya tampilan sendiri.
        listenWhen: (prev, curr) =>
            (curr.message != null && curr.message != prev.message) ||
            (curr.exportedFile != null &&
                curr.exportedFile != prev.exportedFile),
        listener: (context, state) {
          if (state.message != null && state.message != '') {
            ScaffoldMessenger.of(context)
              ..hideCurrentSnackBar()
              ..showSnackBar(SnackBar(content: Text(state.message!)));
          }

          final file = state.exportedFile;
          if (file != null && mounted) {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => file.name.toLowerCase().endsWith('.pdf')
                    ? PdfPreviewPage(file: file)
                    : CsvPreviewPage(file: file),
              ),
            );
          }
        },
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: CustomScrollView(
              controller: _scroll,
              physics: const AlwaysScrollableScrollPhysics(),
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                  sliver: SliverToBoxAdapter(
                      child: _Header(state: state, search: _search)),
                ),
                ..._content(context, state),
                SliverPadding(
                  padding: const EdgeInsets.all(16),
                  sliver: SliverToBoxAdapter(child: _Footer(state: state)),
                ),
              ],
            ),
          );
        },
      ),
      bottomNavigationBar: BlocBuilder<HistoryBloc, HistoryState>(
        builder: (context, state) {
          return SafeArea(
            top: false,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Tombol ekspor selalu terlihat, tidak ikut scroll daftar.
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: state.exporting
                              ? null
                              : () => context.read<HistoryBloc>().add(
                                    HistoryExportRequested(
                                      month: DateTime.now(),
                                      asPdf: false,
                                    ),
                                  ),
                          icon: const Icon(Icons.table_chart_outlined),
                          label: const Text('Ekspor CSV'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: state.exporting
                              ? null
                              : () => context.read<HistoryBloc>().add(
                                    HistoryExportRequested(
                                      month: DateTime.now(),
                                      asPdf: true,
                                    ),
                                  ),
                          icon: const Icon(Icons.picture_as_pdf_outlined),
                          label: const Text('Ekspor PDF'),
                        ),
                      ),
                    ],
                  ),
                ),
                if (state.exporting)
                  const Padding(
                    padding: EdgeInsets.only(bottom: 8),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),
                NavigationBar(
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
              ],
            ),
          );
        },
      ),
    );
  }

  List<Widget> _content(BuildContext context, HistoryState state) {
    final empty = state.items.isEmpty;

    if (empty &&
        (state.status == HistoryStatus.loading ||
            state.status == HistoryStatus.initial)) {
      return const [
        SliverToBoxAdapter(
          child: Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: Center(child: CircularProgressIndicator()),
          ),
        ),
      ];
    }

    if (empty && state.status == HistoryStatus.failure) {
      return [
        SliverToBoxAdapter(
          child: _Message(
            icon: Icons.cloud_off_outlined,
            text: state.message ?? 'Riwayat gagal dimuat.',
            actionLabel: 'Coba Lagi',
            onAction: () =>
                context.read<HistoryBloc>().add(const HistoryRefreshed()),
          ),
        ),
      ];
    }

    if (empty) {
      return [
        SliverToBoxAdapter(
          child: state.filter.isFiltering
              ? const _Message(
                  icon: Icons.search_off,
                  text: 'Tidak ada pengujian yang cocok dengan pencarian ini.',
                )
              : _Message(
                  icon: Icons.history,
                  text: 'Belum ada riwayat analisis. '
                      'Mulai pemindaian pertama Anda.',
                  actionLabel: 'Mulai Pemindaian',
                  onAction: () => context.push('/scan'),
                ),
        ),
      ];
    }

    return [
      SliverPadding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        sliver: SliverList.builder(
          itemCount: state.items.length,
          itemBuilder: (context, index) =>
              _HistoryTile(analysis: state.items[index]),
        ),
      ),
    ];
  }
}

class _FilterChip extends StatelessWidget {
  final String label;
  final bool selected;
  final bool expanded;
  final bool showCheckmark;
  final VoidCallback onTap;

  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
    this.expanded = false,
    this.showCheckmark = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final background =
        selected ? colors.primaryContainer : colors.surfaceContainerHighest;
    final foreground =
        selected ? colors.onPrimaryContainer : colors.onSurfaceVariant;

    final content = Row(
      mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (showCheckmark && selected) ...[
          Icon(
            Icons.check,
            size: 16,
            color: foreground,
          ),
          const SizedBox(width: 4),
        ],
        Flexible(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                color: foreground,
              ),
            ),
          ),
        ),
      ],
    );

    return SizedBox(
      height: 40,
      width: expanded ? double.infinity : null,
      child: Material(
        color: background,
        borderRadius: BorderRadius.circular(14),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: expanded ? 8 : 12,
            ),
            child: content,
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final HistoryState state;
  final TextEditingController search;

  const _Header({required this.state, required this.search});

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final bloc = context.read<HistoryBloc>();
    final total = state.summary?.total;

    final count = '${state.items.length}${state.hasMore ? '+' : ''}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          total == null
              ? 'Catatan pengujian mutu beras'
              : 'Total $total catatan pengujian mutu beras',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            color: colors.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 48,
          child: TextField(
            controller: search,
            onChanged: (value) => bloc.add(HistoryQueryChanged(value)),
            style: const TextStyle(fontSize: 14),
            decoration: const InputDecoration(
              isDense: true,
              prefixIcon: Icon(Icons.search, size: 20),
              prefixIconConstraints: BoxConstraints(
                minWidth: 44,
                minHeight: 48,
              ),
              hintText: 'Cari kode sampel...',
              hintStyle: TextStyle(fontSize: 14),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        LayoutBuilder(
          builder: (context, constraints) {
            final textScaler = MediaQuery.textScalerOf(context);
            final fontScale = textScaler.scale(14) / 14;
            final useHorizontalScroll =
                constraints.maxWidth < 328 || fontScale > 1.15;

            if (useHorizontalScroll) {
              return SizedBox(
                height: 40,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: Grade.values.length + 1,
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    if (index == 0) {
                      return _FilterChip(
                        label: 'Semua',
                        selected: state.filter.grade == null,
                        showCheckmark: true,
                        onTap: () => bloc.add(const HistoryGradeChanged(null)),
                      );
                    }

                    final grade = Grade.values[index - 1];
                    return _FilterChip(
                      label: grade.label,
                      selected: state.filter.grade == grade,
                      onTap: () => bloc.add(HistoryGradeChanged(grade)),
                    );
                  },
                ),
              );
            }

            return SizedBox(
              height: 40,
              child: Row(
                children: [
                  Expanded(
                    child: _FilterChip(
                      label: 'Semua',
                      selected: state.filter.grade == null,
                      showCheckmark: true,
                      expanded: true,
                      onTap: () => bloc.add(const HistoryGradeChanged(null)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  for (var i = 0; i < Grade.values.length; i++) ...[
                    Expanded(
                      child: _FilterChip(
                        label: Grade.values[i].label,
                        selected: state.filter.grade == Grade.values[i],
                        expanded: true,
                        onTap: () => bloc.add(
                          HistoryGradeChanged(Grade.values[i]),
                        ),
                      ),
                    ),
                    if (i < Grade.values.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),
            );
          },
        ),
        const SizedBox(height: 16),
        Text(
          state.filter.isFiltering
              ? '$count HASIL'
              : '$count PENGUJIAN TERBARU',
          style: TextStyle(
            fontSize: 10,
            color: colors.onSurfaceVariant,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 4),
      ],
    );
  }
}

class _HistoryTile extends StatelessWidget {
  final Analysis analysis;

  const _HistoryTile({required this.analysis});

  @override
  Widget build(BuildContext context) {
    final grade = analysis.grade;
    final color = grade == null ? Colors.grey : gradeColor(grade);

    // `enhanced` (~70 KB) jauh lebih ringan daripada `original` yang bisa
    // beberapa MB; cukup untuk thumbnail 44 px.
    final thumbnail =
        analysis.images['enhanced'] ?? analysis.images['original'];

    final confidence = analysis.confidence;

    return Card(
      elevation: 0,
      child: ListTile(
        leading: ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
            width: 44,
            height: 44,
            child: thumbnail == null
                ? Container(
                    color:
                        Theme.of(context).colorScheme.surfaceContainerHighest,
                    child: const Icon(Icons.grain, color: Colors.brown),
                  )
                : AuthNetworkImage(
                    url: thumbnail,
                    width: 44,
                    height: 44,
                    cacheWidth: 132,
                  ),
          ),
        ),
        title: Text(
          analysis.sampleCode,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
        ),
        subtitle: Text(
          [
            _formatDate(analysis.createdAt),
            if (confidence != null)
              'keyakinan ${confidence.toStringAsFixed(1)}%',
          ].join(' • '),
          style: const TextStyle(fontSize: 11),
        ),
        trailing: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              grade?.label ?? '-',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 11,
              ),
            ),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
        // Halaman hasil membaca Analysis dari `extra`.
        onTap: () => context.push('/result', extra: analysis),
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  final HistoryState state;

  const _Footer({required this.state});

  @override
  Widget build(BuildContext context) {
    final summary = state.summary;

    return Column(
      children: [
        if (state.loadingMore)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
          ),
        if (summary != null) ...[
          const SizedBox(height: 4),
          _MonthCard(summary: summary),
        ],
        // Tombol ekspor dipindahkan ke bottomNavigationBar agar selalu terlihat.
      ],
    );
  }
}

class _MonthCard extends StatelessWidget {
  final HistorySummary summary;

  const _MonthCard({required this.summary});

  @override
  Widget build(BuildContext context) {
    final avg = summary.monthAvgConfidence;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Theme.of(context)
            .colorScheme
            .primaryContainer
            .withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Ringkasan Bulan Ini',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 5),
          Text(
            '${summary.monthTotal} pengujian',
            style: const TextStyle(
              color: AppTheme.blue,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          if (avg != null) ...[
            const SizedBox(height: 2),
            Text(
              'Rata-rata keyakinan model ${avg.toStringAsFixed(1)}%',
              style: TextStyle(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
                fontSize: 12,
              ),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              for (final grade in Grade.values)
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        '${summary.countOf(grade)}',
                        style: TextStyle(
                          color: gradeColor(grade),
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        grade.label,
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Message extends StatelessWidget {
  final IconData icon;
  final String text;
  final String? actionLabel;
  final VoidCallback? onAction;

  const _Message({
    required this.icon,
    required this.text,
    this.actionLabel,
    this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
          const SizedBox(height: 12),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          if (actionLabel != null) ...[
            const SizedBox(height: 16),
            OutlinedButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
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
