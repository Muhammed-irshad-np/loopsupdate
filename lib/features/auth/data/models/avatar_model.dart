import 'package:f2cflutter/features/auth/data/datasources/avatar_datasource.dart';

class Avatars {

  factory Avatars.fromMapFromDB(Map<String, dynamic> json) {
    final Avatars data = Avatars(
        id: json[AvatarDao.id] as int?,
        avatarUrl: json[AvatarDao.avatarUrl] as String?,
        userId: json[AvatarDao.userId] as String?,
        userName: json[AvatarDao.userName] as String?,);
    return data;
  }
  Avatars({this.id, this.avatarUrl, this.userId, this.userName});

  final int? id;
  final String? avatarUrl;
  final String? userId;
  final String? userName;

  Map<String, dynamic> toMapToDb() => {
        AvatarDao.avatarUrl: avatarUrl,
        AvatarDao.userId: userId,
        AvatarDao.userName: userName,
      };
}
