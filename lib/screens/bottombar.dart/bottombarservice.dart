import 'package:stacked/stacked.dart';

class BottomBarService with ReactiveServiceMixin {
  ReactiveValue<bool> _isBottomBarVisible = ReactiveValue(true);

  BottomBarService() {
    listenToReactiveValues([_isBottomBarVisible]);
  }

  bool get isBottomBarVisible => _isBottomBarVisible.value;

  void setBottomBarVisibility(bool isVisible) {
    _isBottomBarVisible.value = isVisible;
  }
}
