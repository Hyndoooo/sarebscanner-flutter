import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../../../../core/theme/app_theme.dart';
import '../bloc/analysis_bloc.dart';

class ProgressPage extends StatelessWidget {
  final String analysisId;

  const ProgressPage({super.key, required this.analysisId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          sl<AnalysisBloc>()..add(AnalysisWatchRequested(analysisId)),
      child: _ProgressView(analysisId: analysisId),
    );
  }
}

class _ProgressView extends StatefulWidget {
  final String analysisId;

  const _ProgressView({required this.analysisId});

  @override
  State<_ProgressView> createState() => _ProgressViewState();
}

class _ProgressViewState extends State<_ProgressView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _glowController;

  @override
  void initState() {
    super.initState();
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AnalysisBloc, AnalysisState>(
      listener: (context, state) {
        if (state is AnalysisSuccess) {
          context.go('/analysis/${widget.analysisId}');
        }
        if (state is AnalysisCancelledState) context.go('/home');
      },
      builder: (context, state) {
        final isProcessing = state is AnalysisInProgress;
        final progress =
            isProcessing ? state.analysis.progress.clamp(0, 100) : 0;
        final stage = isProcessing
            ? state.analysis.stage ?? 'Memproses analisis...'
            : state is AnalysisUploading
                ? 'Mengunggah gambar sampel...'
                : 'Menunggu proses analisis...';

        return Scaffold(
          appBar: AppBar(title: const Text('Memproses Analisis')),
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedBuilder(
                    animation: _glowController,
                    builder: (context, child) {
                      final pulse = 0.4 + _glowController.value * 0.6;
                      return Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.blue.withValues(
                                alpha: 0.35 * pulse,
                              ),
                              blurRadius: 12 + 18 * pulse,
                              spreadRadius: 2 + 4 * pulse,
                            ),
                          ],
                        ),
                        child: child,
                      );
                    },
                    child: SizedBox(
                      width: 76,
                      height: 76,
                      child: CircularProgressIndicator(
                        value: isProcessing && progress > 0
                            ? progress / 100
                            : null,
                        strokeWidth: 7,
                        color: AppTheme.blue,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    isProcessing ? '$progress%' : 'Sedang diproses',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: AppTheme.blue,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(stage, textAlign: TextAlign.center),
                  const SizedBox(height: 28),
                  TextButton(
                    onPressed: () => context
                        .read<AnalysisBloc>()
                        .add(AnalysisCancelled(widget.analysisId)),
                    child: const Text('Batalkan'),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
