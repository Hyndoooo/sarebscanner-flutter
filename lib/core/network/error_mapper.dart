import 'package:dio/dio.dart';

import '../error/exceptions.dart';

Exception mapDioError(DioException e) {
  if (e.response?.statusCode == 401) return const UnauthorizedException();
  if (e.type == DioExceptionType.connectionError ||
      e.type == DioExceptionType.connectionTimeout) {
    return const NetworkException();
  }
  return ServerException(
    e.response?.data is Map ? '${(e.response!.data as Map)['detail']}' : 'Server error',
    statusCode: e.response?.statusCode,
  );
}
