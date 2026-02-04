import 'package:f2cflutter/features/auth/auth.dart' show AvatarDao;
import 'package:f2cflutter/features/auth/auth.dart' show Avatars;
import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;

class AvatarProvider extends DisposableProvider {

  List<Avatars> avatarsFromDB = [];
  bool isAvatarLoading = false;

  Future<List<Avatars>> fetchAvatarFromDb() async {
    final res = await AvatarDao().queryAllRows();
    if (res.isNotEmpty) {
      avatarsFromDB = res;
    }
    notifyListeners();
    return avatarsFromDB;
  }

  void changeLoaderOnAvatar({bool status = false}) {
    isAvatarLoading = status;
    notifyListeners();
  }

  @override
  void disposeValues() {
    isAvatarLoading = false;
  }
}
