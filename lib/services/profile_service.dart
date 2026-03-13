import 'package:dio/dio.dart';
import 'api_client.dart';

class UserProfileModel {
  final int id;
  final String name;
  final String email;
  final String mobile;
  final String? kycUrl;

  final String? fatherName;
  final String? gender;
  final String? aadhaar;
  final String? pan;
  final String? state;
  final String? city;
  final String? district;
  final String? address;
  final String? pincode;
  final String? country;
  final String? dob;
  final String? alternateMobile;
  final String? maritalStatus;
  final String? occupation;
  final String? directorName;
  final String? gstin;
  final List<String> segment;

  const UserProfileModel({
    required this.id,
    required this.name,
    required this.email,
    required this.mobile,
    required this.kycUrl,
    this.fatherName,
    this.gender,
    this.aadhaar,
    this.pan,
    this.state,
    this.city,
    this.district,
    this.address,
    this.pincode,
    this.country,
    this.dob,
    this.alternateMobile,
    this.maritalStatus,
    this.occupation,
    this.directorName,
    this.gstin,
    this.segment = const [],
  });

  bool get isKycDone => kycUrl != null && kycUrl!.trim().isNotEmpty;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    String read(String key) => (json[key] ?? '').toString();

    return UserProfileModel(
      id: json['id'] ?? 0,
      name: read('full_name'),
      email: read('email'),
      mobile: read('mobile'),
      kycUrl: json['kyc_url']?.toString(),
      fatherName: json['father_name']?.toString(),
      gender: json['gender']?.toString(),
      aadhaar: json['aadhaar']?.toString(),
      pan: json['pan']?.toString(),
      state: json['state']?.toString(),
      city: json['city']?.toString(),
      district: json['district']?.toString(),
      address: json['address']?.toString(),
      pincode: json['pincode']?.toString(),
      country: json['country']?.toString(),
      dob: json['dob']?.toString(),
      alternateMobile: json['alternate_mobile']?.toString(),
      maritalStatus: json['marital_status']?.toString(),
      occupation: json['occupation']?.toString(),
      directorName: json['director_name']?.toString(),
      gstin: json['gstin']?.toString(),
      segment:
          (json['segment'] as List?)?.map((e) => e.toString()).toList() ?? [],
    );
  }
}

class ProfileService {
  Future<UserProfileModel> getMyProfile() async {
    try {
      final Response response = await ApiClient.dio.get('auth/me');
      final data = Map<String, dynamic>.from(response.data as Map);
      return UserProfileModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message']?.toString() ??
            e.response?.data?['detail']?.toString() ??
            e.message ??
            'Failed to load profile',
      );
    } catch (_) {
      throw Exception('Failed to load profile');
    }
  }

  Future<UserProfileModel> updateMyProfile({
    required String email,
    required String fullName,
    String? mobile,
    String? directorName,
    String? fatherName,
    String? gender,
    String? state,
    String? city,
    String? district,
    String? address,
    String? pincode,
    String? country,
    String? dob,
    String? gstin,
    String? alternateMobile,
    String? occupation,
    String? maritalStatus,
    List<String>? segment,
  }) async {
    try {
      final body = {
        "email": _nullIfEmpty(email),
        "full_name": _nullIfEmpty(fullName),
        "mobile": _nullIfEmpty(mobile), // backend support required
        "director_name": _nullIfEmpty(directorName),
        "father_name": _nullIfEmpty(fatherName),
        "gender": _nullIfEmpty(gender),
        "state": _nullIfEmpty(state),
        "city": _nullIfEmpty(city),
        "district": _nullIfEmpty(district),
        "address": _nullIfEmpty(address),
        "pincode": _nullIfEmpty(pincode),
        "country": _nullIfEmpty(country),
        "dob": _nullIfEmpty(dob),
        "gstin": _nullIfEmpty(gstin),
        "alternate_mobile": _nullIfEmpty(alternateMobile),
        "marital_status": _nullIfEmpty(maritalStatus),
        "occupation": _nullIfEmpty(occupation),
        "segment": (segment == null || segment.isEmpty) ? null : segment,
      };

      final Response response = await ApiClient.dio.put('auth/me', data: body);

      final data = Map<String, dynamic>.from(response.data as Map);
      return UserProfileModel.fromJson(data);
    } on DioException catch (e) {
      throw Exception(
        e.response?.data?['message']?.toString() ??
            e.response?.data?['detail']?.toString() ??
            e.message ??
            'Failed to update profile',
      );
    } catch (_) {
      throw Exception('Failed to update profile');
    }
  }

  static String? _nullIfEmpty(String? value) {
    if (value == null) return null;
    final v = value.trim();
    return v.isEmpty ? null : v;
  }
}
