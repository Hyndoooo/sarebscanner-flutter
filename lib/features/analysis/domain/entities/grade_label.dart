import 'analysis.dart';

/// Label mutu persis seperti yang dipakai backend (kolom `grade`).
extension GradeLabel on Grade {
  String get label => switch (this) {
        Grade.bagus => 'Bagus',
        Grade.sedang => 'Sedang',
        Grade.kurangBaik => 'Kurang Baik',
      };
}
