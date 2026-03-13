import 'package:flutter/foundation.dart';
import '../../../services/profile_service.dart';

class ProfileManager extends ChangeNotifier {
  ProfileManager._();
  static final ProfileManager instance = ProfileManager._();

  final ProfileService _profileService = ProfileService();

  UserProfileModel? _profile;
  bool _isLoading = false;
  String? _error;
  Future<UserProfileModel?>? _ongoingRequest;

  UserProfileModel? get profile => _profile;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasProfile => _profile != null;

  Future<UserProfileModel?> loadProfile({bool forceRefresh = false}) async {
    if (!forceRefresh && _profile != null) {
      return _profile;
    }

    if (_ongoingRequest != null) {
      return _ongoingRequest;
    }

    _ongoingRequest = _load();
    final result = await _ongoingRequest;
    _ongoingRequest = null;
    return result;
  }

  Future<UserProfileModel?> _load() async {
    try {
      _isLoading = true;
      _error = null;
      notifyListeners();

      final result = await _profileService.getMyProfile();
      _profile = result;
      return result;
    } catch (e) {
      _error = e.toString().replaceFirst("Exception: ", "");
      return _profile;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void setProfile(UserProfileModel profile) {
    _profile = profile;
    _error = null;
    notifyListeners();
  }

  Future<UserProfileModel?> refreshProfile() async {
    return loadProfile(forceRefresh: true);
  }

  void clearProfile() {
    _profile = null;
    _error = null;
    _isLoading = false;
    _ongoingRequest = null;
    notifyListeners();
  }
}
