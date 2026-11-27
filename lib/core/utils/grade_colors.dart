import 'package:flutter/material.dart';

import '../../features/analysis/domain/entities/analysis.dart';

Color gradeColor(Grade g) => switch (g) {
      Grade.bagus => Colors.green,
      Grade.sedang => Colors.orange,
      Grade.kurangBaik => Colors.red,
    };
