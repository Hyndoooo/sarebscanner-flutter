import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../../core/constants/api_constants.dart';
import '../../../../core/error/exceptions.dart';
import '../../../../core/network/error_mapper.dart';
import '../models/app_user_model.dart';

abstract class AuthRemoteDataSource {
  Future<AppUserModel> signInWithGoogle();
  Future<AppUserModel?> currentUser();
  Future<void> signOut();
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth auth;
  final Dio dio;

  final GoogleSignIn google = GoogleSignIn.instance;

  late final Future<void> _googleInitialization;

  AuthRemoteDataSourceImpl({
    required this.auth,
    required this.dio,
  }) {
    _googleInitialization = google.initialize();
  }

  @override
  Future<AppUserModel> signInWithGoogle() async {
    await _googleInitialization;

    try {
      if (!google.supportsAuthenticate()) {
        throw UnsupportedError(
          'Metode autentikasi Google tidak didukung platform ini.',
        );
      }

      final account = await google.authenticate();

      final googleAuth = account.authentication;
      final idToken = googleAuth.idToken;

      if (idToken == null) {
        throw const UnauthorizedException();
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      await auth.signInWithCredential(credential);

      return await _syncMe();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const UnauthorizedException();
      }
      rethrow;
    }
  }

  @override
  Future<AppUserModel?> currentUser() async {
    if (auth.currentUser == null) {
      return null;
    }

    return _syncMe();
  }

  @override
  Future<void> signOut() async {
    await _googleInitialization;
    await google.signOut();
    await auth.signOut();
  }

  Future<AppUserModel> _syncMe() async {
    try {
      final firebaseUser = auth.currentUser;

      if (firebaseUser == null) {
        throw const UnauthorizedException();
      }

      final idToken = await firebaseUser.getIdToken();

      if (idToken == null) {
        throw const UnauthorizedException();
      }

      print('========== SAREBSCANNER DEBUG ==========');
      print('Firebase Email: ${firebaseUser.email}');
      print('Firebase UID: ${firebaseUser.uid}');
      print('Firebase ID Token: $idToken');
      print('API Base URL: ${ApiConstants.baseUrl}');
      print('Mengirim request ke /api/v1/auth/me');

      final res = await dio.get(
        '/api/v1/auth/me',
        options: Options(
          headers: {
            'Authorization': 'Bearer $idToken',
          },
        ),
      );

      print('API Status: ${res.statusCode}');
      print('API Response: ${res.data}');
      print('========================================');

      return AppUserModel.fromJson(
        res.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      print('========== DIO ERROR ==========');
      print('Type: ${e.type}');
      print('Message: ${e.message}');
      print('URL: ${e.requestOptions.uri}');
      print('Status: ${e.response?.statusCode}');
      print('Response: ${e.response?.data}');
      print('================================');

      throw mapDioError(e);
    } catch (e, stackTrace) {
      print('========== SYNC ERROR ==========');
      print('Error: $e');
      print('StackTrace: $stackTrace');
      print('================================');

      rethrow;
    }
  }
}
