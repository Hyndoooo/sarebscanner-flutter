import 'package:dio/dio.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/error_mapper.dart';
import '../models/batch_model.dart';

abstract class BatchRemoteDataSource {
  Future<BatchModel> createBatch(String? name);
  Future<BatchDetailModel> getBatch(String id);
}

class BatchRemoteDataSourceImpl implements BatchRemoteDataSource {
  final Dio dio;

  BatchRemoteDataSourceImpl(this.dio);

  @override
  Future<BatchModel> createBatch(String? name) async {
    try {
      final trimmed = name?.trim() ?? '';

      final response = await dio.post(
        ApiConstants.batches,
        data: {if (trimmed.isNotEmpty) 'name': trimmed},
      );

      final data = response.data;

      if (data is! Map) {
        throw const ServerException('Format data batch tidak valid');
      }

      return BatchModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }

  @override
  Future<BatchDetailModel> getBatch(String id) async {
    try {
      final response = await dio.get(ApiConstants.batchById(id));
      final data = response.data;

      if (data is! Map) {
        throw const ServerException('Format data batch tidak valid');
      }

      return BatchDetailModel.fromJson(Map<String, dynamic>.from(data));
    } on DioException catch (e) {
      throw mapDioError(e);
    }
  }
}
