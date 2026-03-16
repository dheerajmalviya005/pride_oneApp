import 'api_client.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'dart:io';
import 'package:dio/dio.dart';

import '../screens/profile/sub_profile_screens/profile_manager.dart';

class UserService {
  Future<Map<String, dynamic>> getLatestIpos({
    String section = "current",
    int skip = 0,
    int limit = 10,
  }) async {
    final res = await ApiClient.dio.get(
      "ipo/latest",
      queryParameters: {"section": section, "skip": skip, "limit": limit},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getLatestResultCalendar({
    int skip = 0,
    int limit = 20,
  }) async {
    final res = await ApiClient.dio.get(
      "result-calendar/latest",
      queryParameters: {"skip": skip, "limit": limit},
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getPreopenMovers({
    String index = "NIFTY50",
    String filterType = "GAINERS",
    int limit = 50,
  }) async {
    final res = await ApiClient.dio.get(
      "today-stock/",
      queryParameters: {
        "index": index,
        "filter_type": filterType,
        "limit": limit,
      },
    );
    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getLatestCorporateActions({
    int page = 1,
    int pageSize = 50,
  }) async {
    final res = await ApiClient.dio.get(
      "corporate-action/latest",
      queryParameters: {"page": page, "page_size": pageSize},
    );

    return Map<String, dynamic>.from(res.data);
  }

  Future<Map<String, dynamic>> getMarketAndSectors({List<int>? indices}) async {
    final qp = <String, dynamic>{};
    if (indices != null && indices.isNotEmpty) {
      qp["indices"] = indices.join(",");
    }

    final res = await ApiClient.dio.get(
      "market-and-sectors/",
      queryParameters: qp.isEmpty ? null : qp,
    );

    return Map<String, dynamic>.from(res.data);
  }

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
      deviceName = iosInfo.utsname.machine ?? "iPhone";
    }

    var profile = ProfileManager.instance.profile;
    profile ??= await ProfileManager.instance.loadProfile();

    if (profile == null) {
      throw Exception("Profile not loaded");
    }

    final body = {
      "name": profile.name ?? "",
      "email": profile.email ?? "",
      "number": profile.mobile ?? "",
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
}
