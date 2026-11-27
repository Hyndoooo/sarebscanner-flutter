import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/di/injection_container.dart';
import '../bloc/analysis_bloc.dart';

class ProgressPage extends StatelessWidget {
  final String analysisId;
  const ProgressPage({super.key, required this.analysisId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => sl<AnalysisBloc>()..add(AnalysisWatchRequested(analysisId)),
      child: BlocConsumer<AnalysisBloc, AnalysisState>(
        listener: (context, state) {
          if (state is AnalysisSuccess) context.go('/analysis/$analysisId');
        },
        builder: (context, state) {
          final progress = state is AnalysisInProgress ? state.analysis.progress : 0;
          final stage = state is AnalysisInProgress ? state.analysis.stage ?? '' : '';
          return Scaffold(
            appBar: AppBar(title: const Text('Memproses Analisis')),
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(value: progress / 100),
                  const SizedBox(height: 16),
                  Text('$progress% $stage'),
                  TextButton(
                    onPressed: () =>
                        context.read<AnalysisBloc>().add(AnalysisCancelled(analysisId)),
                    child: const Text('Batalkan'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
