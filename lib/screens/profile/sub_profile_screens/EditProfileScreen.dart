import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../services/profile_service.dart';
import '../../../core/constants/assets.dart';

class EditProfileScreen extends StatefulWidget {
  final UserProfileModel profile;

  const EditProfileScreen({super.key, required this.profile});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  late final TextEditingController _fullNameCtrl;
  late final TextEditingController _emailCtrl;
  late final TextEditingController _mobileCtrl;
  late final TextEditingController _fatherNameCtrl;
  late final TextEditingController _genderCtrl;
  late final TextEditingController _aadhaarCtrl;
  late final TextEditingController _panCtrl;
  late final TextEditingController _stateCtrl;
  late final TextEditingController _cityCtrl;
  late final TextEditingController _districtCtrl;
  late final TextEditingController _addressCtrl;
  late final TextEditingController _pincodeCtrl;
  late final TextEditingController _countryCtrl;
  late final TextEditingController _dobCtrl;
  late final TextEditingController _alternateMobileCtrl;
  late final TextEditingController _maritalStatusCtrl;
  late final TextEditingController _occupationCtrl;
  late final TextEditingController _segmentCtrl;

  final ProfileService _profileService = ProfileService();

  bool _saving = false;
  String? _saveError;

  bool get _isKycDone {
    final url = widget.profile.kycUrl ?? "";
    return url.trim().isNotEmpty;
  }

  String? get _genderAsset {
    final gender = (widget.profile.gender ?? "").trim().toLowerCase();

    if (gender == "male" || gender == "m") {
      return AppAssets.men;
    }
    if (gender == "female" || gender == "f") {
      return AppAssets.women;
    }
    return null;
  }

  @override
  void initState() {
    super.initState();

    _fullNameCtrl = TextEditingController(text: widget.profile.name);
    _emailCtrl = TextEditingController(text: widget.profile.email);
    _mobileCtrl = TextEditingController(text: widget.profile.mobile);
    _fatherNameCtrl = TextEditingController(
      text: widget.profile.fatherName ?? "",
    );
    _genderCtrl = TextEditingController(text: widget.profile.gender ?? "");
    _aadhaarCtrl = TextEditingController(text: widget.profile.aadhaar ?? "");
    _panCtrl = TextEditingController(text: widget.profile.pan ?? "");
    _stateCtrl = TextEditingController(text: widget.profile.state ?? "");
    _cityCtrl = TextEditingController(text: widget.profile.city ?? "");
    _districtCtrl = TextEditingController(text: widget.profile.district ?? "");
    _addressCtrl = TextEditingController(text: widget.profile.address ?? "");
    _pincodeCtrl = TextEditingController(text: widget.profile.pincode ?? "");
    _countryCtrl = TextEditingController(text: widget.profile.country ?? "");
    _dobCtrl = TextEditingController(text: widget.profile.dob ?? "");
    _alternateMobileCtrl = TextEditingController(
      text: widget.profile.alternateMobile ?? "",
    );
    _maritalStatusCtrl = TextEditingController(
      text: widget.profile.maritalStatus ?? "",
    );
    _occupationCtrl = TextEditingController(
      text: widget.profile.occupation ?? "",
    );
    _segmentCtrl = TextEditingController(
      text: widget.profile.segment.join(", "),
    );
  }

  @override
  void dispose() {
    _fullNameCtrl.dispose();
    _emailCtrl.dispose();
    _mobileCtrl.dispose();
    _fatherNameCtrl.dispose();
    _genderCtrl.dispose();
    _aadhaarCtrl.dispose();
    _panCtrl.dispose();
    _stateCtrl.dispose();
    _cityCtrl.dispose();
    _districtCtrl.dispose();
    _addressCtrl.dispose();
    _pincodeCtrl.dispose();
    _countryCtrl.dispose();
    _dobCtrl.dispose();
    _alternateMobileCtrl.dispose();
    _maritalStatusCtrl.dispose();
    _occupationCtrl.dispose();
    _segmentCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(BuildContext context, String label) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        color: AppColors.textMuted(context),
        fontWeight: FontWeight.w600,
      ),
      filled: true,
      fillColor: AppColors.isDark(context)
          ? const Color(0xFF171717)
          : const Color(0xFFFFFBF3),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: AppColors.border(context)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.border(context).withOpacity(0.75),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: AppColors.border(context).withOpacity(0.75),
        ),
      ),
    );
  }

  Widget _sectionTitle(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w900,
          color: AppColors.text(context),
        ),
      ),
    );
  }

  Widget _sectionCard(BuildContext context, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context).withOpacity(0.65)),
        boxShadow: [
          if (!AppColors.isDark(context))
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 16,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: Column(children: children),
    );
  }

  Widget _field(
    BuildContext context,
    String label,
    TextEditingController ctrl, {
    bool readOnly = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: ctrl,
        readOnly: readOnly,
        style: TextStyle(
          color: readOnly
              ? AppColors.textMuted(context)
              : AppColors.text(context),
          fontWeight: FontWeight.w700,
        ),
        decoration: _inputDecoration(context, label),
      ),
    );
  }

  Future<void> _saveProfile() async {
    setState(() {
      _saving = true;
      _saveError = null;
    });

    try {
      final updatedProfile = await _profileService.updateMyProfile(
        email: _emailCtrl.text.trim(),
        fullName: _fullNameCtrl.text.trim(),
        directorName: widget.profile.directorName,
        fatherName: _fatherNameCtrl.text.trim(),
        gender: _genderCtrl.text.trim(),
        state: _stateCtrl.text.trim(),
        city: _cityCtrl.text.trim(),
        district: _districtCtrl.text.trim(),
        address: _addressCtrl.text.trim(),
        pincode: _pincodeCtrl.text.trim(),
        country: _countryCtrl.text.trim(),
        dob: _dobCtrl.text.trim(),
        gstin: widget.profile.gstin,
        alternateMobile: _alternateMobileCtrl.text.trim(),
        maritalStatus: _maritalStatusCtrl.text.trim(),
        occupation: _occupationCtrl.text.trim(),
        segment: widget.profile.segment,
      );

      if (!mounted) return;
      Navigator.pop(context, updatedProfile);
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _saveError = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _saving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
                child: Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 42,
                        height: 42,
                        decoration: BoxDecoration(
                          color: AppColors.card(context),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.border(context).withOpacity(0.7),
                          ),
                        ),
                        child: Icon(
                          Icons.arrow_back_ios_new_rounded,
                          size: 18,
                          color: text,
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        "Edit Profile",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                          color: text,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: AppColors.card(context),
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(
                            color: AppColors.border(context).withOpacity(0.65),
                          ),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 62,
                              height: 62,
                              decoration: BoxDecoration(
                                color: AppColors.primary.withOpacity(0.12),
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.25),
                                ),
                              ),
                              child: ClipOval(
                                child: _genderAsset != null
                                    ? Image.asset(
                                        _genderAsset!,
                                        width: 62,
                                        height: 62,
                                        fit: BoxFit.cover,
                                      )
                                    : Center(
                                        child: Text(
                                          (_fullNameCtrl.text.isNotEmpty
                                                  ? _fullNameCtrl.text[0]
                                                  : "U")
                                              .toUpperCase(),
                                          style: const TextStyle(
                                            fontSize: 24,
                                            fontWeight: FontWeight.w900,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _fullNameCtrl.text.isNotEmpty
                                        ? _fullNameCtrl.text
                                        : "Unnamed User",
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.w900,
                                      color: text,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _emailCtrl.text,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                      color: sub,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 6,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _isKycDone
                                          ? AppColors.lightSuccessSoft
                                          : AppColors.lightSurfaceWarm,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: _isKycDone
                                            ? AppColors.success(
                                                context,
                                              ).withOpacity(0.25)
                                            : AppColors.primary.withOpacity(
                                                0.25,
                                              ),
                                      ),
                                    ),
                                    child: Text(
                                      _isKycDone ? "KYC DONE" : "KYC PENDING",
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w900,
                                        color: _isKycDone
                                            ? AppColors.success(context)
                                            : AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),
                      _sectionTitle(context, "Basic Information"),
                      _sectionCard(context, [
                        _field(
                          context,
                          "Full Name",
                          _fullNameCtrl,
                          readOnly: true,
                        ),
                        _field(context, "Email", _emailCtrl),
                        _field(context, "Mobile", _mobileCtrl, readOnly: true),
                        _field(
                          context,
                          "Alternate Mobile",
                          _alternateMobileCtrl,
                        ),
                        _field(
                          context,
                          "Date of Birth",
                          _dobCtrl,
                          readOnly: true,
                        ),
                        _field(context, "Gender", _genderCtrl, readOnly: true),
                        _field(
                          context,
                          "Segment",
                          _segmentCtrl,
                          readOnly: true,
                        ),
                      ]),

                      const SizedBox(height: 16),
                      _sectionTitle(context, "Family & Personal"),
                      _sectionCard(context, [
                        _field(
                          context,
                          "Father Name",
                          _fatherNameCtrl,
                          readOnly: true,
                        ),
                        _field(
                          context,
                          "Marital Status",
                          _maritalStatusCtrl,
                          readOnly: true,
                        ),
                        _field(context, "Occupation", _occupationCtrl),
                      ]),

                      const SizedBox(height: 16),
                      _sectionTitle(context, "KYC Details"),
                      _sectionCard(context, [
                        _field(context, "PAN", _panCtrl, readOnly: true),
                        _field(
                          context,
                          "Aadhaar",
                          _aadhaarCtrl,
                          readOnly: true,
                        ),
                      ]),

                      const SizedBox(height: 16),
                      _sectionTitle(context, "Address"),
                      _sectionCard(context, [
                        _field(context, "Address", _addressCtrl),
                        _field(context, "City", _cityCtrl, readOnly: true),
                        _field(
                          context,
                          "District",
                          _districtCtrl,
                          readOnly: true,
                        ),
                        _field(context, "State", _stateCtrl, readOnly: true),
                        _field(
                          context,
                          "Country",
                          _countryCtrl,
                          readOnly: true,
                        ),
                        _field(
                          context,
                          "Pincode",
                          _pincodeCtrl,
                          readOnly: true,
                        ),
                      ]),

                      if (_saveError != null) ...[
                        const SizedBox(height: 8),
                        Text(
                          _saveError!,
                          style: const TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],

                      const SizedBox(height: 22),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _saving ? null : _saveProfile,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 15),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                          ),
                          child: _saving
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Save Changes",
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w900,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
