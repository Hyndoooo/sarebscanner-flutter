import 'package:equatable/equatable.dart';

class AppUser extends Equatable {
  final String uid;
  final String fullName;
  final String email;
  final String? photoUrl;

  const AppUser({
    required this.uid,
    required this.fullName,
    required this.email,
    this.photoUrl,
  });

  @override
  List<Object?> get props => [uid, fullName, email, photoUrl];
}
