import 'package:flutter/material.dart';

import '../../features/analysis/domain/entities/analysis.dart';
import '../theme/app_theme.dart';

/// Warna mutu; sama dengan yang dipakai halaman hasil analisis.
Color gradeColor(Grade g) => switch (g) {
      Grade.bagus => AppTheme.green,
      Grade.sedang => Colors.orange,
      Grade.kurangBaik => Colors.red,
    };
