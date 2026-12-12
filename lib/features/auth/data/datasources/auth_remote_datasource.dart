import 'package:dio/dio.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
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
    _googleInitialization = google.initialize(
      serverClientId:
          '1074244641034-drqq0bsuqhh0ecehl1a8ri99276kv431.apps.googleusercontent.com',
    );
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
        throw const AuthException(
          'Google tidak mengembalikan ID token. Periksa konfigurasi OAuth Android.',
        );
      }

      final credential = GoogleAuthProvider.credential(
        idToken: idToken,
      );

      await auth.signInWithCredential(credential);

      return await _syncMe();
    } on FirebaseAuthException catch (e) {
      debugPrint('FirebaseAuthException: ${e.code} - ${e.message}');
      throw AuthException('Firebase Auth gagal (${e.code}).');
    } on GoogleSignInException catch (e) {
      debugPrint('GoogleSignInException: ${e.code}');
      if (e.code == GoogleSignInExceptionCode.canceled) {
        throw const UnauthorizedException();
      }
      throw AuthException('Google Sign-In gagal (${e.code}).');
    } on UnsupportedError catch (e) {
      throw AuthException(e.message?.toString() ??
          'Google Sign-In tidak didukung di platform ini.');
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

      final res = await dio.get(
        ApiConstants.me,
        options: Options(
          headers: {
            'Authorization': 'Bearer $idToken',
          },
        ),
      );

      return AppUserModel.fromJson(
        res.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw mapDioError(e);
    } catch (e) {
      rethrow;
    }
  }
}
