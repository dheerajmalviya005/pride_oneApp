import 'package:dio/dio.dart';
import 'auth_storage.dart';

class PushTokenService {
  static const String _url =
      'https://test-rented.pridecons.com/api/v1/push-notification/users/register-push-token';

  final Dio _dio = Dio();

  Future<void> registerPushToken(String fcmToken) async {
    try {
      if (fcmToken.trim().isEmpty) return;

      final accessToken = await AuthStorage.getAccessToken();
      if (accessToken == null || accessToken.isEmpty) return;

      await _dio.post(
        _url,
        data: {"push_token": fcmToken},
        options: Options(
          headers: {
            "Authorization": "Bearer $accessToken",
            "Content-Type": "application/json",
          },
        ),
      );
    } catch (e) {
      print("Push token register failed: $e");
    }
  }
}
