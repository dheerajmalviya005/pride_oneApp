import '../../services/auth_storage.dart';
import '../navigation/app_navigator.dart';

class SessionManager {
  static bool _isSessionExpiredHandling = false;

  static Future<void> handleSessionExpired() async {
    if (_isSessionExpiredHandling) return;

    _isSessionExpiredHandling = true;

    try {
      await AuthStorage.clearTokens();

      final navigator = AppNavigator.navigatorKey.currentState;
      if (navigator != null) {
        navigator.pushNamedAndRemoveUntil('/login', (route) => false);
      }
    } finally {
      _isSessionExpiredHandling = false;
    }
  }
}
