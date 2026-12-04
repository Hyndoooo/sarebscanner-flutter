import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/error_mapper.dart';
import '../../../analysis/data/models/analysis_model.dart';
import '../../domain/entities/exported_file.dart';
import '../../domain/entities/history_filter.dart';
import '../models/history_summary_model.dart';
import '../../../analysis/domain/entities/grade_label.dart';

abstract class HistoryRemoteDataSource {
  Future<List<AnalysisModel>> getHistory(HistoryFilter filter);
  Future<HistorySummaryModel> getSummary();
  Future<ExportedFile> exportMonth(DateTime month, {required bool asPdf});
}

class HistoryRemoteDataSourceImpl implements HistoryRemoteDataSource {
  final Dio dio;

  HistoryRemoteDataSourceImpl(this.dio);

  @override
  Future<List<AnalysisModel>> getHistory(HistoryFilter filter) async {
    try {
      final query = filter.query.trim();

      final response = await dio.get(
        ApiConstants.analyses,
        queryParameters: {
          'status': 'done',
          'skip': filter.skip,
          'limit': filter.limit,
          if (filter.grade != null) 'grade': filter.grade!.label,
          if (query.isNotEmpty) 'q': query,
        },
      );

      final data = response.data;

      if (data is! List) {
        throw const ServerException('Format data riwayat tidak valid');
      }

      return data
          .whereType<Map>()
          .map((e) => AnalysisModel.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<HistorySummaryModel> getSummary() async {
    try {
      final response = await dio.get(ApiConstants.analysesSummary);
      final data = response.data;

      if (data is! Map) {
        throw const ServerException('Format ringkasan riwayat tidak valid');
      }

      return HistorySummaryModel.fromJson(
        Map<String, dynamic>.from(data),
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<ExportedFile> exportMonth(
    DateTime _month, {
    required bool asPdf,
  }) async {
    const period = 'semua';
    final extension = asPdf ? 'pdf' : 'csv';
    final name = 'riwayat-sarebscanner-$period.$extension';

    try {
      final response = await dio.get<List<int>>(
        ApiConstants.exportAnalyses,
        queryParameters: {
          'tz_offset': DateTime.now().timeZoneOffset.inMinutes,
        },
        options: Options(
          responseType: ResponseType.bytes,
        ),
      );

      final bytes = response.data;

      if (bytes == null || bytes.isEmpty) {
        throw const ServerException('Berkas rekap kosong');
      }

      final outputBytes =
          asPdf ? await _createPdf(bytes, 'Semua Riwayat') : bytes;

      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/$name');

      await file.writeAsBytes(outputBytes, flush: true);

      return ExportedFile(
        path: file.path,
        name: name,
      );
    } on DioException catch (e) {
      debugPrint('========== EXPORT ERROR ==========');
      debugPrint('STATUS: ${e.response?.statusCode}');
      debugPrint('REQUEST: ${e.requestOptions.uri}');
      debugPrint('RESPONSE: ${_decodeResponse(e.response?.data)}');
      debugPrint('==================================');

      throw _mapExportError(e);
    }
  }

  Future<List<int>> _createPdf(
    List<int> csvBytes,
    String period,
  ) async {
    final csvText =
        utf8.decode(csvBytes, allowMalformed: true).replaceFirst('\uFEFF', '');

    final rows = const CsvToListConverter(
      shouldParseNumbers: false,
      eol: '\n',
    ).convert(csvText);

    if (rows.isEmpty) {
      throw const ServerException(
        'Tidak ada data untuk dibuat menjadi PDF',
      );
    }

    final headers = rows.first.map((e) => e.toString()).toList();
    final dataRows = rows.skip(1).where((r) => r.isNotEmpty).toList();

    final document = pw.Document();

    document.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4.landscape,
        margin: const pw.EdgeInsets.all(28),
        build: (context) => [
          pw.Text(
            'Rekap Riwayat Analisis SarebScanner',
            style: pw.TextStyle(
              fontSize: 18,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 5),
          pw.Text('Periode: $period'),
          pw.SizedBox(height: 16),
          pw.TableHelper.fromTextArray(
            headers: headers,
            data: dataRows
                .map(
                  (row) => List<String>.generate(
                    headers.length,
                    (i) => i < row.length ? row[i].toString() : '',
                  ),
                )
                .toList(),
            headerStyle: pw.TextStyle(
              fontWeight: pw.FontWeight.bold,
              color: PdfColors.white,
              fontSize: 8,
            ),
            headerDecoration: const pw.BoxDecoration(
              color: PdfColors.blueGrey800,
            ),
            cellStyle: const pw.TextStyle(fontSize: 7),
            cellAlignment: pw.Alignment.centerLeft,
            cellPadding: const pw.EdgeInsets.all(5),
            border: pw.TableBorder.all(
              color: PdfColors.grey400,
              width: 0.4,
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text(
            'Jumlah analisis: ${dataRows.length}',
            style: const pw.TextStyle(fontSize: 9),
          ),
        ],
      ),
    );

    return document.save();
  }

  String _decodeResponse(dynamic data) {
    if (data == null) return 'Tidak ada response';

    try {
      if (data is List<int>) {
        return utf8.decode(data, allowMalformed: true);
      }

      if (data is Map || data is List) {
        return jsonEncode(data);
      }

      return data.toString();
    } catch (e) {
      return 'Gagal membaca response: $e';
    }
  }

  Exception _mapExportError(DioException e) {
    final responseText = _decodeResponse(e.response?.data);

    try {
      final decoded = jsonDecode(responseText);

      if (decoded is Map && decoded['detail'] != null) {
        final detail = decoded['detail'];

        if (detail is String) {
          return ServerException(
            detail,
            statusCode: e.response?.statusCode,
          );
        }

        if (detail is List) {
          final messages = detail.map((item) {
            if (item is Map) {
              final location = item['loc'];
              final message = item['msg'];

              return '${location ?? 'Field'}: ${message ?? item}';
            }

            return item.toString();
          }).join('\n');

          return ServerException(
            messages,
            statusCode: e.response?.statusCode,
          );
        }
      }
    } catch (_) {
      // Response bukan JSON.
    }

    return ServerException(
      responseText.isNotEmpty
          ? responseText
          : 'Gagal mengekspor riwayat analisis.',
      statusCode: e.response?.statusCode,
    );
  }
}
