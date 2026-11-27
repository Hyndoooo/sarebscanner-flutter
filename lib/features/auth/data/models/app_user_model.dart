// import '../../domain/entities/app_user.dart';

// class AppUserModel extends AppUser {
//   const AppUserModel({
//     required super.uid,
//     required super.fullName,
//     required super.email,
//     super.photoUrl,
//   });

//   factory AppUserModel.fromJson(Map<String, dynamic> json) => AppUserModel(
//         uid: json['firebase_uid'] as String,
//         fullName: json['full_name'] as String,
//         email: json['email'] as String,
//         photoUrl: json['photo_url'] as String?,
//       );
// }

import '../../domain/entities/app_user.dart';

class AppUserModel extends AppUser {
  const AppUserModel({
    required super.uid,
    required super.fullName,
    required super.email,
    super.photoUrl,
  });

  factory AppUserModel.fromJson(Map<String, dynamic> json) {
    return AppUserModel(
      uid: (json['uid'] ?? json['firebase_uid'] ?? '').toString(),
      fullName: (json['full_name'] ?? '').toString(),
      email: (json['email'] ?? '').toString(),
      photoUrl: json['photo_url']?.toString(),
    );
  }
}
