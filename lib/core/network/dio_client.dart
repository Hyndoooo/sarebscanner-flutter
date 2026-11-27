import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/api_constants.dart';
import 'auth_interceptor.dart';

class DioClient {
  static Dio create(FirebaseAuth auth) {
    final dio = Dio(
      BaseOptions(
        baseUrl: ApiConstants.baseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 60),
      ),
    );
    dio.interceptors.add(AuthInterceptor(auth));
    return dio;
  }
}
