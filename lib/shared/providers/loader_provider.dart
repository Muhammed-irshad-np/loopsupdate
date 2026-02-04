import 'package:f2cflutter/shared/providers/providers.dart' show DisposableProvider;

class LoadingProvider extends DisposableProvider {
  bool isLoading = false;
  void startLoader() {
    if (!isLoading) {
      isLoading = true;
      notifyListeners();
    }
  }

  void stopLoader() {
    if (isLoading) {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void disposeValues() {
   
  }
}
