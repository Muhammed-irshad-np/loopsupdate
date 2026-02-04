import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;
import 'package:f2cflutter/utils/internet_connectivity_check.dart';

class NetworkProvider extends DisposableProvider {
  bool networkStatus = false;
  Future<bool> checkInternet() async {
    final Map<String, dynamic> checkinternet = await NetworkChecker().isAvailable as Map<String, dynamic>;
    networkStatus = checkinternet['status'] as bool;
    notifyListeners();
    return networkStatus;
  }

  @override
  void disposeValues() {
  
  }
}
