abstract class AnalysisLocalDataSource {
  Future<void> cacheResult(Map<String, dynamic> row);
}

class AnalysisLocalDataSourceImpl implements AnalysisLocalDataSource {
  @override
  Future<void> cacheResult(Map<String, dynamic> row) async {
    // TODO: simpan ke tabel SQLite analysis_cache (lihat schema.sql)
  }
}
