class ApiConstants {
  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://api.sarebscanner.my.id',
  );

  // API PREFIX
  static const apiPrefix = '/api/v1';

  // AUTH
  static const me = '$apiPrefix/auth/me';

  // ANALYSIS
  static const analyses = '$apiPrefix/analyses';
  static String analysisById(String id) => '$apiPrefix/analyses/$id';

  static String analysisReport(String id) => '$apiPrefix/analyses/$id/report';

  static const analysesSummary = '$apiPrefix/analyses/summary';

  static const exportAnalyses = '$apiPrefix/analyses/export';

  // BATCH
  static const batches = '$apiPrefix/batches';
  static String batchById(String id) => '$apiPrefix/batches/$id';

  // POLLING
  static const pollInterval = Duration(seconds: 1);
}
