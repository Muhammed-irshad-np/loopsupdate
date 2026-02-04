import '../datasources/version_datasource.dart' show VersionDao;

class Version {

  factory Version.fromMapFromDB(Map<String, dynamic> json) {
    final Version data = Version(
      id: json[VersionDao.id] as int?,
      currentVersion: json[VersionDao.currentVersion] as String?,
      newVersion: json[VersionDao.newVersion] as String?,
    );
    return data;
  }
  Version({
    this.id,
    this.currentVersion,
    this.newVersion,
  });

  final int? id;
  final String? currentVersion;
  final String? newVersion;

  Map<String, dynamic> toMapToDb() => {
        VersionDao.id: id,
        VersionDao.currentVersion: currentVersion,
        VersionDao.newVersion: newVersion,
      };
}
