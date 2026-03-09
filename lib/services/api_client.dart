import 'package:dio/dio.dart';
import 'auth_storage.dart';

class ApiClient {
  static final Dio dio =
      Dio(
          BaseOptions(
            baseUrl: "https://test-rented.pridecons.com/api/v1/",
            connectTimeout: const Duration(seconds: 20),
            receiveTimeout: const Duration(seconds: 20),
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
            onError: (error, handler) {
              print("========== API ERROR ==========");
              print("STATUS: ${error.response?.statusCode}");
              print("ERROR: ${error.response?.data}");

              handler.next(error);
            },
          ),
        );
}
