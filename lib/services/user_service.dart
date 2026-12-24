import 'api_client.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:dio/dio.dart';

import '../screens/profile/sub_profile_screens/profile_manager.dart';

class UserService {
  Future<Map<String, dynamic>> getServicePlans() async {
    final res = await ApiClient.dio.get("service/plan/");
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> createPayment({
    required int serviceId,
    required int amount,
  }) async {
    final deviceInfo = DeviceInfoPlugin();
    String deviceName = "unknown";

    if (Platform.isAndroid) {
      final androidInfo = await deviceInfo.androidInfo;
      deviceName = "${androidInfo.brand} ${androidInfo.model}";
    } else if (Platform.isIOS) {
      final iosInfo = await deviceInfo.iosInfo;
      deviceName = iosInfo.utsname.machine;
    }

    var profile = ProfileManager.instance.profile;
    profile ??= await ProfileManager.instance.loadProfile();

    if (profile == null) {
      throw Exception("Profile not loaded");
    }

    final body = {
      "name": profile.name,
      "email": profile.email,
      "number": profile.mobile,
      "service_id": serviceId.toString(),
      "amount": amount.toString(),
      "consent": true,
      "consent_text": "User agreed to MITC terms",
      "tz_offset_minutes": DateTime.now().timeZoneOffset.inMinutes,
      "channel": "APP",
      "purpose": "PAYMENT",
      "device_info": {"device": deviceName},
    };

    print("========== API REQUEST ==========");
    print("URL: service/payment/");
    print("BODY: $body");

    try {
      final response = await ApiClient.dio.post("service/payment/", data: body);

      print("========== API SUCCESS ==========");
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE: ${response.data}");

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      print("========== API ERROR ==========");
      print("STATUS CODE: ${e.response?.statusCode}");
      print("ERROR DATA: ${e.response?.data}");
      print("ERROR MESSAGE: ${e.message}");
      rethrow;
    } catch (e) {
      print("========== UNKNOWN ERROR ==========");
      print(e);
      rethrow;
    }
  }

  Future<Map<String, dynamic>> getPaymentStatus(String orderId) async {
    print("========== PAYMENT STATUS API REQUEST ==========");
    print("URL: service/payment/status");
    print("QUERY: {order_id: $orderId}");

    try {
      final response = await ApiClient.dio.get(
        "service/payment/status",
        queryParameters: {"order_id": orderId},
      );

      print("========== PAYMENT STATUS API SUCCESS ==========");
      print("STATUS CODE: ${response.statusCode}");
      print("RESPONSE: ${response.data}");

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      print("========== PAYMENT STATUS API ERROR ==========");
      print("STATUS CODE: ${e.response?.statusCode}");
      print("ERROR DATA: ${e.response?.data}");
      print("ERROR MESSAGE: ${e.message}");
      rethrow;
    } catch (e) {
      print("========== PAYMENT STATUS UNKNOWN ERROR ==========");
      print(e);
      rethrow;
    }
  }

  Future<dynamic> getNewsHome() async {
    print("========== API REQUEST ==========");
    print("URL: news-ai/news/home");
    print("METHOD: GET");

    try {
      final response = await ApiClient.dio.get("news-ai/news/home");

      print("========== API RESPONSE ==========");
      print("STATUS: ${response.statusCode}");
      print("DATA: ${response.data}");

      return response.data;
    } on DioException catch (e) {
      print("========== API ERROR ==========");
      print("STATUS: ${e.response?.statusCode}");
      print("DATA: ${e.response?.data}");
      print("MESSAGE: ${e.message}");
      rethrow;
    } catch (e) {
      print("========== UNKNOWN ERROR ==========");
      print(e);
      rethrow;
    }
  }
}
