import 'dart:io';

import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/error_mapper.dart';
import '../models/analysis_model.dart';

abstract class AnalysisRemoteDataSource {
  Future<AnalysisModel> submit(
    File image,
    String sampleCode,
    String? variety,
    String? batchId,
  );

  Future<AnalysisModel> get(String id);
  Future<void> cancel(String id);
}

class AnalysisRemoteDataSourceImpl implements AnalysisRemoteDataSource {
  final Dio dio;

  AnalysisRemoteDataSourceImpl(this.dio);

  Future<String> _getFirebaseToken() async {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      throw Exception('Silakan login terlebih dahulu.');
    }

    final token = await user.getIdToken();

    if (token == null || token.isEmpty) {
      throw Exception('Firebase ID Token tidak tersedia.');
    }

    return token;
  }

  @override
  Future<AnalysisModel> submit(
    File image,
    String sampleCode,
    String? variety,
    String? batchId,
  ) async {
    try {
      final token = await _getFirebaseToken();

      final form = FormData.fromMap({
        'sample_code': sampleCode,
        if (batchId != null && batchId.isNotEmpty) 'batch_id': batchId,
        'image': await MultipartFile.fromFile(image.path),
      });

      final response = await dio.post(
        ApiConstants.analyses,
        data: form,
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
            'Accept': 'application/json',
          },
        ),
      );

      return AnalysisModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<AnalysisModel> get(String id) async {
    try {
      final token = await _getFirebaseToken();

      final response = await dio.get(
        ApiConstants.analysisById(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );

      return AnalysisModel.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<void> cancel(String id) async {
    try {
      final token = await _getFirebaseToken();

      await dio.delete(
        ApiConstants.analysisById(id),
        options: Options(
          headers: {
            'Authorization': 'Bearer $token',
          },
        ),
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
