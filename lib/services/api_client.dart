import 'package:dio/dio.dart';
import 'auth_storage.dart';
import '../core/storage/session_manager.dart';

class ApiClient {
  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: "https://test-rented.pridecons.com/api/v1/",
            headers: {
              "Content-Type": "application/json",
              "Accept": "application/json",
            },
          ),
        )
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) async {
              print("========== API REQUEST ==========");
              print("URL: ${options.uri}");
              print("METHOD: ${options.method}");
              print("BODY: ${options.data}");

              final token = await AuthStorage.getAccessToken();

              print("ACCESS TOKEN: $token");

              if (token != null && token.isNotEmpty) {
                options.headers["Authorization"] = "Bearer $token";
              }

              handler.next(options);
            },
            onResponse: (response, handler) {
              print("========== API RESPONSE ==========");
              print("STATUS: ${response.statusCode}");
              print("DATA: ${response.data}");

              handler.next(response);
            },
            onError: (error, handler) async {
              print("========== API ERROR ==========");
              print("STATUS: ${error.response?.statusCode}");
              print("ERROR: ${error.response?.data}");

              final statusCode = error.response?.statusCode;
              final data = error.response?.data;
              final path = error.requestOptions.path.toLowerCase();

              final isAuthApi =
                  path.contains("auth/login") ||
                  path.contains("auth/register") ||
                  path.contains("auth/send-otp") ||
                  path.contains("auth/verify-otp") ||
                  path.contains("auth/login-otp") ||
                  path.contains("auth/login-otp/verify") ||
                  path.contains("auth/forgot-password") ||
                  path.contains("auth/reset-password");

              final isTokenExpired =
                  statusCode == 401 ||
                  statusCode == 403 ||
                  _containsExpiredTokenMessage(data);

              if (isTokenExpired && !isAuthApi) {
                await SessionManager.handleSessionExpired();
              }

              handler.next(error);
            },
          ),
        );

  static bool _containsExpiredTokenMessage(dynamic data) {
    if (data == null) return false;

    final text = data.toString().toLowerCase();

    return text.contains("token expired") ||
        text.contains("access token expired") ||
        text.contains("signature has expired") ||
        text.contains("invalid token") ||
        text.contains("not authenticated") ||
        text.contains("could not validate credentials") ||
        text.contains("authentication credentials were not provided");
  }
}
