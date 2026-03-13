import 'package:dio/dio.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'api_client.dart';
import 'auth_storage.dart';
import 'push_token_service.dart';

class AuthService {
  final PushTokenService _pushTokenService = PushTokenService();

  Future<void> _registerPushTokenIfAvailable() async {
    try {
      final String? fcmToken = await FirebaseMessaging.instance.getToken();

      if (fcmToken == null || fcmToken.isEmpty) {
        print("FCM token not available, push token API not called");
        return;
      }

      await _pushTokenService.registerPushToken(fcmToken);
      print("Push token registered successfully");
    } catch (e) {
      print("Error while registering push token: $e");
    }
  }

  Future<Map<String, dynamic>> register({
    required String email,
    required String mobile,
    required String password,
    required String fullName,
    required List<String> segment,
  }) async {
    final body = {
      "email": email,
      "mobile": mobile,
      "password": password,
      "full_name": fullName,
      "segment": segment,
    };

    try {
      final response = await ApiClient.dio.post("auth/register", data: body);

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw e.response?.data ?? e.message ?? "Registration failed";
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> sendOtp({required String phoneNumber}) async {
    final body = {"phone_number": phoneNumber};

    try {
      final response = await ApiClient.dio.post("auth/send-otp", data: body);

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw e.response?.data ?? e.message ?? "Failed to resend OTP";
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> verifyOtp({
    required String phoneNumber,
    required String otp,
  }) async {
    final body = {"phone_number": phoneNumber, "otp": otp};

    try {
      final response = await ApiClient.dio.post("auth/verify-otp", data: body);

      final data = Map<String, dynamic>.from(response.data);

      final token =
          data["access_token"] ??
          data["token"] ??
          data["data"]?["access_token"] ??
          data["data"]?["token"];

      if (token != null && token.toString().isNotEmpty) {
        await AuthStorage.saveAccessToken(token.toString());
        await _registerPushTokenIfAvailable();
      } else {
        print("NO TOKEN FOUND IN VERIFY OTP RESPONSE");
      }

      return data;
    } on DioException catch (e) {
      throw e.response?.data ?? e.message ?? "OTP verification failed";
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> forgotPassword({
    required String identifier,
  }) async {
    final value = identifier.trim();

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    final mobileRegex = RegExp(r'^\d{10}$');

    final isEmail = emailRegex.hasMatch(value);
    final isMobile = mobileRegex.hasMatch(value);

    final Map<String, dynamic> body = {};

    if (isEmail) {
      body["email"] = value;
    } else if (isMobile) {
      body["phone_number"] = value;
    }

    try {
      final response = await ApiClient.dio.post(
        "auth/forgot-password",
        data: body,
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw e.response?.data ?? e.message ?? "Forgot password failed";
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> resetPassword({
    required String phoneNumber,
    required String otp,
    required String newPassword,
  }) async {
    final body = {
      "phone_number": phoneNumber,
      "otp": otp,
      "new_password": newPassword,
    };

    try {
      final response = await ApiClient.dio.post(
        "auth/reset-password",
        data: body,
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw e.response?.data ?? e.message ?? "Reset password failed";
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> login({
    required String identifier,
    required String password,
  }) async {
    final value = identifier.trim();

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    final mobileRegex = RegExp(r'^\d{10}$');

    if (!emailRegex.hasMatch(value) && !mobileRegex.hasMatch(value)) {
      throw "Please enter valid email or mobile number";
    }

    final body = {"username": value, "password": password.trim()};

    try {
      final response = await ApiClient.dio.post(
        "auth/login",
        data: body,
        options: Options(
          contentType: Headers.formUrlEncodedContentType,
          headers: {"Content-Type": Headers.formUrlEncodedContentType},
        ),
      );

      final data = Map<String, dynamic>.from(response.data);

      final accessToken =
          data["access_token"] ??
          data["token"] ??
          data["data"]?["access_token"] ??
          data["data"]?["token"];

      final refreshToken =
          data["refresh_token"] ?? data["data"]?["refresh_token"];

      if (accessToken != null && accessToken.toString().isNotEmpty) {
        await AuthStorage.saveAccessToken(accessToken.toString());
      }

      if (refreshToken != null && refreshToken.toString().isNotEmpty) {
        await AuthStorage.saveRefreshToken(refreshToken.toString());
      }

      if (accessToken != null && accessToken.toString().isNotEmpty) {
        await _registerPushTokenIfAvailable();
      }

      return data;
    } on DioException catch (e) {
      throw e.response?.data?["message"] ??
          e.response?.data.toString() ??
          e.message ??
          "Login failed";
    }
  }

  Future<Map<String, dynamic>> sendLoginOtp({
    required String identifier,
  }) async {
    final value = identifier.trim();

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    final mobileRegex = RegExp(r'^\d{10}$');

    final Map<String, dynamic> body = {};

    if (emailRegex.hasMatch(value)) {
      body["email"] = value;
    } else if (mobileRegex.hasMatch(value)) {
      body["phone_number"] = value;
    } else {
      throw "Please enter valid email or mobile number";
    }

    try {
      final response = await ApiClient.dio.post("auth/login-otp", data: body);

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      throw e.response?.data?["message"] ??
          e.response?.data.toString() ??
          e.message ??
          "OTP send failed";
    }
  }

  Future<Map<String, dynamic>> verifyLoginOtp({
    required String identifier,
    required String otp,
  }) async {
    final value = identifier.trim();

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    final mobileRegex = RegExp(r'^\d{10}$');

    final Map<String, dynamic> body = {"otp": otp};

    if (emailRegex.hasMatch(value)) {
      body["email"] = value;
    } else if (mobileRegex.hasMatch(value)) {
      body["phone_number"] = value;
    } else {
      throw "Please enter valid email or mobile number";
    }

    try {
      final response = await ApiClient.dio.post(
        "auth/login-otp/verify",
        data: body,
      );

      final data = Map<String, dynamic>.from(response.data);

      final accessToken =
          data["access_token"] ??
          data["token"] ??
          data["data"]?["access_token"] ??
          data["data"]?["token"];

      final refreshToken =
          data["refresh_token"] ?? data["data"]?["refresh_token"];

      if (accessToken != null && accessToken.toString().isNotEmpty) {
        await AuthStorage.saveAccessToken(accessToken.toString());
      }

      if (refreshToken != null && refreshToken.toString().isNotEmpty) {
        await AuthStorage.saveRefreshToken(refreshToken.toString());
      }

      if (accessToken != null && accessToken.toString().isNotEmpty) {
        await _registerPushTokenIfAvailable();
      }

      return data;
    } on DioException catch (e) {
      throw e.response?.data?["message"] ??
          e.response?.data.toString() ??
          e.message ??
          "OTP verification failed";
    }
  }

  Future<Map<String, dynamic>> deleteAccount() async {
    try {
      final response = await ApiClient.dio.delete("auth/me");

      await AuthStorage.clearTokens();

      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data);
      }

      return {"message": "Account deleted successfully"};
    } on DioException catch (e) {
      throw e.response?.data?["message"] ??
          e.response?.data?["detail"] ??
          e.response?.data.toString() ??
          e.message ??
          "Delete account failed";
    } catch (e) {
      rethrow;
    }
  }

  Future<Map<String, dynamic>> logout() async {
    try {
      final refreshToken = await AuthStorage.getRefreshToken();

      final response = await ApiClient.dio.post(
        "auth/logout",
        data: {"token": refreshToken ?? ""},
      );

      await AuthStorage.clearTokens();

      if (response.data is Map<String, dynamic>) {
        return Map<String, dynamic>.from(response.data);
      }

      return {"message": "Logout successful"};
    } on DioException catch (e) {
      await AuthStorage.clearTokens();

      throw e.response?.data?["message"] ??
          e.response?.data?["detail"] ??
          e.response?.data.toString() ??
          e.message ??
          "Logout failed";
    } catch (e) {
      await AuthStorage.clearTokens();
      rethrow;
    }
  }
}
