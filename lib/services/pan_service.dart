import 'package:dio/dio.dart';
import 'api_client.dart';

class PanService {
  static Future<Map<String, dynamic>> verifyPan(String panNumber) async {
    try {
      final response = await ApiClient.dio.post(
        "micro-pan-verification",
        data: {"pannumber": panNumber},
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final data = response.data;

      if (data is Map<String, dynamic>) {
        return data;
      }

      return {
        "success": false,
        "message": "Invalid response format",
        "data": null,
      };
    } on DioException catch (e) {
      final res = e.response?.data;

      if (res is Map<String, dynamic>) {
        if (res["message"] != null) {
          throw res["message"].toString();
        }
        if (res["detail"] != null) {
          throw res["detail"].toString();
        }
      }

      throw "PAN verification failed";
    } catch (e) {
      throw e.toString();
    }
  }
}

class KycService {
  static Future<Map<String, dynamic>> submitAppKyc({
    required String pan,
    required String fullName,
    required String fatherName,
    required String gender,
    required String dob,
    required String address,
    required String city,
    required String district,
    required String state,
    required String pincode,
    required String country,
    required String aadhaar,
    required String alternateMobile,
    required String maritalStatus,
    required String occupation,
    String gstin = "",
  }) async {
    try {
      final response = await ApiClient.dio.post(
        "kyc/app-kyc",
        data: {
          "pan": pan,
          "full_name": fullName,
          "father_name": fatherName,
          "gender": gender,
          "dob": dob,
          "address": address,
          "city": city,
          "district": district,
          "state": state,
          "pincode": pincode,
          "country": country,
          "aadhaar": aadhaar,
          "alternate_mobile": alternateMobile,
          "marital_status": maritalStatus,
          "occupation": occupation,
          "gstin": gstin,
        },
        options: Options(contentType: Headers.formUrlEncodedContentType),
      );

      final data = response.data;
      if (data is Map<String, dynamic>) {
        return data;
      }

      return {"success": false, "message": "Invalid response format"};
    } on DioException catch (e) {
      final res = e.response?.data;

      if (res is Map<String, dynamic>) {
        if (res["message"] != null) {
          throw res["message"].toString();
        }
        if (res["detail"] != null) {
          throw res["detail"].toString();
        }
      }

      throw "KYC submit failed";
    } catch (e) {
      throw e.toString();
    }
  }
}
