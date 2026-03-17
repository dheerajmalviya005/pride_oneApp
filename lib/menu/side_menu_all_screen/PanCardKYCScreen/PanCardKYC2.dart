import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../core/constants/assets.dart';
import '../../../services/pan_service.dart';
import '../PanCardKYCScreen/pan/webview_kyc_screen.dart';

class PanCardKyc2Screen extends StatefulWidget {
  const PanCardKyc2Screen({super.key});

  @override
  State<PanCardKyc2Screen> createState() => _PanCardKyc2ScreenState();
}

class _PanCardKyc2ScreenState extends State<PanCardKyc2Screen> {
  final _fullName = TextEditingController();
  final _fatherName = TextEditingController();
  final _altMobile = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();
  final _pincode = TextEditingController();
  final _occupation = TextEditingController();

  final _aadhaar = TextEditingController();
  final _gstin = TextEditingController();
  final _district = TextEditingController();

  String dob = "";
  String nationality = "";
  String gender = "";
  String maritalStatus = "";
  String selectedState = "";
  String country = "";
  String panNumber = "";

  bool lockFullName = false;
  bool lockFatherName = false;
  bool lockAltMobile = false;
  bool lockCity = false;
  bool lockAddress = false;
  bool lockPincode = false;
  bool lockOccupation = false;
  bool lockDob = false;
  bool lockNationality = false;
  bool lockGender = false;
  bool lockMaritalStatus = false;
  bool lockState = false;
  bool lockCountry = false;
  bool lockDistrict = false;

  bool _initialized = false;
  bool _submitting = false;

  final List<String> stateOptions = ["Madhya Pradesh", "Maharashtra", "Delhi"];

  @override
  void dispose() {
    _fullName.dispose();
    _fatherName.dispose();
    _altMobile.dispose();
    _city.dispose();
    _address.dispose();
    _pincode.dispose();
    _occupation.dispose();
    _aadhaar.dispose();
    _gstin.dispose();
    _district.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();

    if (_initialized) return;
    _initialized = true;

    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is Map<String, dynamic>) {
      final response = args["pan_response"];
      final panArg = args["panNumber"] ?? args["pannumber"];

      if (panArg != null) {
        panNumber = panArg.toString();
      }

      if (response is Map<String, dynamic>) {
        _fillDataFromApi(response);
      }
    }
  }

  void _fillDataFromApi(Map<String, dynamic> response) {
    final result = _extractResultMap(response);
    final address = _extractAddressMap(result);

    _setTextIfAvailable(
      _fullName,
      _firstValue(result, [
        "user_full_name",
        "full_name",
        "name",
        "customer_name",
      ]),
      (v) => lockFullName = v,
    );

    _setTextIfAvailable(
      _fatherName,
      _firstValue(result, ["user_father_name", "father_name", "fatherName"]),
      (v) => lockFatherName = v,
    );

    _setTextIfAvailable(
      _altMobile,
      _firstValue(result, [
        "user_phone_number",
        "alternate_mobile",
        "alt_mobile",
        "mobile",
        "phone",
      ]),
      (v) => lockAltMobile = v,
    );

    _setTextIfAvailable(
      _city,
      _firstValue(address, ["city"]),
      (v) => lockCity = v,
    );

    _setTextIfAvailable(
      _address,
      _firstValue(address, ["full", "line_1", "line_2", "street_name"]),
      (v) => lockAddress = v,
    );

    _setTextIfAvailable(
      _pincode,
      _firstValue(address, ["zip", "pincode", "pin_code", "postal_code"]),
      (v) => lockPincode = v,
    );

    _setTextIfAvailable(
      _occupation,
      _firstValue(result, ["occupation"]),
      (v) => lockOccupation = v,
    );

    _setTextIfAvailable(
      _district,
      _firstValue(address, ["district"]),
      (v) => lockDistrict = v,
    );

    final countryValue = _firstValue(address, ["country"]);
    if (countryValue.isNotEmpty) {
      country = countryValue;
      lockCountry = true;
    }

    final dobValue = _firstValue(result, [
      "user_dob",
      "dob",
      "date_of_birth",
      "birth_date",
    ]);
    if (dobValue.isNotEmpty) {
      dob = dobValue;
      lockDob = true;
    }

    final nationalityValue = _firstValue(result, ["nationality"]);
    if (nationalityValue.isNotEmpty) {
      nationality = nationalityValue;
      lockNationality = true;
    }

    final genderValue = _mapGender(
      _firstValue(result, ["user_gender", "gender"]),
    );
    if (genderValue.isNotEmpty) {
      gender = genderValue;
      lockGender = true;
    }

    final maritalValue = _firstValue(result, [
      "marital_status",
      "maritalStatus",
    ]);
    if (maritalValue.isNotEmpty) {
      maritalStatus = maritalValue;
      lockMaritalStatus = true;
    }

    final stateValue = _firstValue(address, ["state"]);
    if (stateValue.isNotEmpty) {
      selectedState = stateValue;
      lockState = true;
      if (!stateOptions.contains(stateValue)) {
        stateOptions.add(stateValue);
      }
    }

    setState(() {});
  }

  Map<String, dynamic> _extractResultMap(Map<String, dynamic> response) {
    final outerData = response["data"];
    if (outerData is Map<String, dynamic>) {
      final result = outerData["result"];
      if (result is Map<String, dynamic>) {
        return result;
      }
      return outerData;
    }
    return response;
  }

  Map<String, dynamic> _extractAddressMap(Map<String, dynamic> result) {
    final address = result["user_address"];
    if (address is Map<String, dynamic>) {
      return address;
    }
    return {};
  }

  String _firstValue(Map<String, dynamic> map, List<String> keys) {
    for (final key in keys) {
      final value = map[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }
    return "";
  }

  String _mapGender(String value) {
    final v = value.trim().toUpperCase();

    if (v == "M") return "Male";
    if (v == "F") return "Female";
    if (v == "O") return "Other";

    return value;
  }

  void _setTextIfAvailable(
    TextEditingController controller,
    String value,
    ValueChanged<bool> onLock,
  ) {
    if (value.isNotEmpty) {
      controller.text = value;
      onLock(true);
    }
  }

  String _fmtYmd(DateTime d) {
    String two(int n) => n.toString().padLeft(2, "0");
    return "${d.year}-${two(d.month)}-${two(d.day)}";
  }

  Future<void> _pickDob() async {
    if (lockDob) return;

    final now = DateTime.now();
    final initial = dob.isNotEmpty ? (DateTime.tryParse(dob) ?? now) : now;

    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1900),
      lastDate: now,
      builder: (ctx, child) {
        return Theme(
          data: Theme.of(ctx).copyWith(
            colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primary),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        dob = _fmtYmd(picked);
      });
    }
  }

  Future<void> _openStateSheet() async {
    if (lockState) return;

    final res = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: Colors.transparent,
      isScrollControlled: false,
      builder: (_) {
        return _StateBottomSheet(
          options: stateOptions,
          selected: selectedState,
        );
      },
    );

    if (res != null) {
      setState(() => selectedState = res);
    }
  }

  Future<void> _submitKyc() async {
    if (panNumber.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("PAN number missing")));
      return;
    }

    if (_fullName.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter full name")));
      return;
    }

    if (_fatherName.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter father name")));
      return;
    }

    if (gender.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select gender")));
      return;
    }

    if (dob.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select DOB")));
      return;
    }

    if (_address.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter address")));
      return;
    }

    if (_city.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter city")));
      return;
    }

    if (selectedState.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please select state")));
      return;
    }

    if (_pincode.text.trim().isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter pincode")));
      return;
    }

    if (_aadhaar.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter Aadhaar number")),
      );
      return;
    }

    if (_aadhaar.text.trim().length != 12) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Aadhaar must be 12 digits")),
      );
      return;
    }

    try {
      setState(() => _submitting = true);

      final response = await KycService.submitAppKyc(
        pan: panNumber,
        fullName: _fullName.text.trim(),
        fatherName: _fatherName.text.trim(),
        gender: gender.trim().toLowerCase(),
        dob: dob.trim(),
        address: _address.text.trim(),
        city: _city.text.trim(),
        district: _district.text.trim(),
        state: selectedState.trim(),
        pincode: _pincode.text.trim(),
        country: country.trim().isEmpty ? "India" : country.trim(),
        aadhaar: _aadhaar.text.trim(),
        alternateMobile: _altMobile.text.trim(),
        maritalStatus: maritalStatus.trim(),
        occupation: _occupation.text.trim(),
        gstin: _gstin.text.trim(),
      );

      final url = _extractRedirectUrl(response);

      if (!mounted) return;

      if (url.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response["message"]?.toString() ?? "URL not found in response",
            ),
          ),
        );
        return;
      }

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => WebviewKycScreen(url: url)),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
      );
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  String _extractRedirectUrl(Map<String, dynamic> response) {
    final possibleKeys = [
      "url",
      "redirect_url",
      "redirectUrl",
      "link",
      "kyc_url",
    ];

    for (final key in possibleKeys) {
      final value = response[key];
      if (value != null && value.toString().trim().isNotEmpty) {
        return value.toString().trim();
      }
    }

    final data = response["data"];
    if (data is Map<String, dynamic>) {
      for (final key in possibleKeys) {
        final value = data[key];
        if (value != null && value.toString().trim().isNotEmpty) {
          return value.toString().trim();
        }
      }
    }

    return "";
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "KYC",
      menuKey: "kyc",
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle(
          statusBarColor: Colors.transparent,
          statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
          statusBarBrightness: isDark ? Brightness.dark : Brightness.light,
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
            child: Column(
              children: [
                _StepperRowStep2(brand: brand),
                const SizedBox(height: 18),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: brand, width: 1),
                  ),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Personal",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                          color: text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        "Please enter your personal details",
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.w500,
                          color: subText,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: SizedBox(
                          width: MediaQuery.of(context).size.width * 0.80,
                          height: 150,
                          child: Image.asset(
                            AppAssets.kycIllustration1,
                            fit: BoxFit.contain,
                          ),
                        ),
                      ),

                      _Input(
                        controller: _fullName,
                        hint: "Full Name",
                        readOnly: lockFullName,
                      ),
                      _Input(
                        controller: _fatherName,
                        hint: "Father Name",
                        readOnly: lockFatherName,
                      ),
                      _Input(
                        controller: _altMobile,
                        hint: "Alternate Mobile (Optional)",
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        readOnly: lockAltMobile,
                      ),

                      InkWell(
                        onTap: _pickDob,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: lockDob
                                ? (isDark
                                      ? AppColors.darkSurface
                                      : const Color(0xFFF5F5F5))
                                : (isDark
                                      ? AppColors.darkSurface
                                      : Colors.white),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : const Color(0xFFE0E0E0),
                              width: 1,
                            ),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                dob.isNotEmpty ? dob : "DOB",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: dob.isNotEmpty ? text : subText,
                                ),
                              ),
                              Icon(
                                Icons.calendar_today,
                                size: 20,
                                color: lockDob
                                    ? (isDark ? Colors.white54 : Colors.grey)
                                    : (isDark
                                          ? Colors.white70
                                          : const Color(0xFF666666)),
                              ),
                            ],
                          ),
                        ),
                      ),

                      _SingleSelectDropdown(
                        label: "Select Nationality",
                        options: const ["Indian", "Other"],
                        selected: nationality,
                        readOnly: lockNationality,
                        onChange: (v) => setState(() => nationality = v),
                      ),
                      _SingleSelectDropdown(
                        label: "Select Gender",
                        options: const ["Male", "Female", "Other"],
                        selected: gender,
                        readOnly: lockGender,
                        onChange: (v) => setState(() => gender = v),
                      ),
                      _SingleSelectDropdown(
                        label: "Select Marital Status",
                        options: const ["Single", "Married"],
                        selected: maritalStatus,
                        readOnly: lockMaritalStatus,
                        onChange: (v) => setState(() => maritalStatus = v),
                      ),

                      InkWell(
                        onTap: _openStateSheet,
                        borderRadius: BorderRadius.circular(8),
                        child: Container(
                          width: double.infinity,
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: lockState
                                ? (isDark
                                      ? AppColors.darkSurface
                                      : const Color(0xFFF5F5F5))
                                : (isDark
                                      ? AppColors.darkSurface
                                      : Colors.white),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark
                                  ? AppColors.darkBorder
                                  : const Color(0xFFE0E0E0),
                              width: 1,
                            ),
                          ),
                          child: Text(
                            selectedState.isNotEmpty
                                ? selectedState
                                : "Select State",
                            style: TextStyle(
                              fontSize: 12,
                              color: selectedState.isNotEmpty ? text : subText,
                            ),
                          ),
                        ),
                      ),

                      _Input(
                        controller: _city,
                        hint: "City",
                        readOnly: lockCity,
                      ),
                      _Input(
                        controller: _district,
                        hint: "District",
                        readOnly: lockDistrict,
                      ),
                      _Input(
                        controller: _address,
                        hint: "Address",
                        readOnly: lockAddress,
                      ),
                      _Input(
                        controller: _pincode,
                        hint: "Pincode",
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(6),
                        ],
                        readOnly: lockPincode,
                      ),
                      _Input(
                        controller: _occupation,
                        hint: "Occupation",
                        readOnly: lockOccupation,
                      ),
                      _Input(
                        controller: _aadhaar,
                        hint: "Aadhaar Number",
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(12),
                        ],
                      ),
                      _Input(
                        controller: _gstin,
                        hint: "GSTIN (Optional)",
                        textCapitalization: TextCapitalization.characters,
                        inputFormatters: [
                          LengthLimitingTextInputFormatter(15),
                          UpperCaseTextFormatter(),
                        ],
                      ),

                      const SizedBox(height: 8),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _submitting ? null : _submitKyc,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: brand,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: _submitting
                              ? const SizedBox(
                                  width: 18,
                                  height: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Text(
                                  "Submit",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StepperRowStep2 extends StatelessWidget {
  final Color brand;
  const _StepperRowStep2({required this.brand});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final inactiveLine = isDark
        ? AppColors.darkBorder
        : const Color(0xFFE0E0E0);
    final textColor = AppColors.textMuted(context);

    Widget circle({required String n, required bool active}) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: active
              ? brand
              : (isDark ? AppColors.darkSurface : Colors.white),
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? brand : const Color(0xFFD0D0D0),
            width: 2,
          ),
        ),
        alignment: Alignment.center,
        child: Text(
          n,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w800,
            color: active ? Colors.black : AppColors.text(context),
          ),
        ),
      );
    }

    Widget labelFlex(String s, TextAlign align) {
      return Expanded(
        child: Text(
          s,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: textColor,
          ),
        ),
      );
    }

    return Column(
      children: [
        SizedBox(
          height: 40,
          width: double.infinity,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 15,
                right: 15,
                top: 15,
                child: Container(
                  height: 5,
                  decoration: BoxDecoration(
                    color: inactiveLine,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Positioned(
                left: 15,
                top: 15,
                child: LayoutBuilder(
                  builder: (context, c) {
                    final w = MediaQuery.of(context).size.width - (16 * 2);
                    final trackW = w - 30;
                    final segW = (trackW * 0.5);
                    return Container(
                      width: segW,
                      height: 5,
                      decoration: BoxDecoration(
                        color: brand,
                        borderRadius: BorderRadius.circular(3),
                      ),
                    );
                  },
                ),
              ),
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    circle(n: "1", active: true),
                    circle(n: "2", active: true),
                    circle(n: "3", active: false),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
        Row(
          children: [
            labelFlex("Pan Card", TextAlign.left),
            labelFlex("Personal Details", TextAlign.center),
            labelFlex("Photo", TextAlign.right),
          ],
        ),
      ],
    );
  }
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;
  final List<TextInputFormatter>? inputFormatters;
  final bool readOnly;
  final TextCapitalization textCapitalization;

  const _Input({
    required this.controller,
    required this.hint,
    this.keyboardType,
    this.inputFormatters,
    this.readOnly = false,
    this.textCapitalization = TextCapitalization.none,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final fill = isDark ? AppColors.darkSurface : Colors.white;
    final readOnlyFill = isDark
        ? AppColors.darkSurface
        : const Color(0xFFF5F5F5);
    final border = isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0);
    final textColor = AppColors.text(context);
    final hintColor = AppColors.textMuted(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        inputFormatters: inputFormatters,
        readOnly: readOnly,
        textCapitalization: textCapitalization,
        style: TextStyle(fontSize: 12, color: textColor),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(fontSize: 12, color: hintColor),
          filled: true,
          fillColor: readOnly ? readOnlyFill : fill,
          contentPadding: const EdgeInsets.all(10),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: border, width: 1),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: AppColors.primary, width: 1.2),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: border, width: 1),
          ),
        ),
      ),
    );
  }
}

class _SingleSelectDropdown extends StatefulWidget {
  final String label;
  final List<String> options;
  final String selected;
  final ValueChanged<String> onChange;
  final bool readOnly;

  const _SingleSelectDropdown({
    required this.label,
    required this.options,
    required this.selected,
    required this.onChange,
    this.readOnly = false,
  });

  @override
  State<_SingleSelectDropdown> createState() => _SingleSelectDropdownState();
}

class _SingleSelectDropdownState extends State<_SingleSelectDropdown> {
  bool open = false;

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final fill = isDark ? AppColors.darkSurface : Colors.white;
    final readOnlyFill = isDark
        ? AppColors.darkSurface
        : const Color(0xFFF5F5F5);
    final border = isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0);
    final hintColor = AppColors.textMuted(context);
    final textColor = AppColors.text(context);
    final dropdownBg = isDark ? AppColors.darkCard : const Color(0xFFFAFAFA);

    return Column(
      children: [
        InkWell(
          onTap: widget.readOnly ? null : () => setState(() => open = !open),
          borderRadius: BorderRadius.circular(8),
          child: Container(
            width: double.infinity,
            margin: EdgeInsets.only(bottom: open ? 6 : 12),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: widget.readOnly ? readOnlyFill : fill,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    widget.selected.isNotEmpty ? widget.selected : widget.label,
                    style: TextStyle(
                      fontSize: 12,
                      color: widget.selected.isNotEmpty ? textColor : hintColor,
                    ),
                  ),
                ),
                Icon(
                  open ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  size: 22,
                  color: widget.readOnly
                      ? (isDark ? Colors.white54 : Colors.grey)
                      : (isDark ? Colors.white70 : const Color(0xFF666666)),
                ),
              ],
            ),
          ),
        ),
        if (open)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: dropdownBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: border, width: 1),
            ),
            child: Column(
              children: widget.options.map((opt) {
                final selected = widget.selected == opt;

                return InkWell(
                  onTap: () {
                    widget.onChange(opt);
                    setState(() => open = false);
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 10,
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 16,
                          height: 16,
                          margin: const EdgeInsets.only(right: 8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF666666),
                              width: 1,
                            ),
                            color: selected
                                ? AppColors.primary
                                : Colors.transparent,
                          ),
                        ),
                        Expanded(
                          child: Text(
                            opt,
                            style: TextStyle(fontSize: 14, color: textColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}

class _StateBottomSheet extends StatelessWidget {
  final List<String> options;
  final String selected;

  const _StateBottomSheet({required this.options, required this.selected});

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final isDark = AppColors.isDark(context);
    final bg = isDark ? AppColors.darkCard : Colors.white;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final border = isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0);

    return SafeArea(
      child: Container(
        height: h * 0.40,
        decoration: BoxDecoration(
          color: bg,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(16),
          ),
        ),
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    "Select State",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: text,
                    ),
                  ),
                ),
                InkWell(
                  onTap: () => Navigator.pop(context),
                  child: Icon(Icons.close, size: 22, color: text),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Expanded(
              child: ListView.builder(
                itemCount: options.length,
                itemBuilder: (_, i) {
                  final opt = options[i];
                  final isSel = opt == selected;

                  return InkWell(
                    onTap: () => Navigator.pop(context, opt),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 20,
                            height: 20,
                            margin: const EdgeInsets.only(right: 8),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: isSel
                                  ? AppColors.primary
                                  : Colors.transparent,
                              border: Border.all(
                                color: isSel
                                    ? AppColors.primary
                                    : (isDark
                                          ? Colors.white70
                                          : const Color(0xFF666666)),
                                width: 1,
                              ),
                            ),
                            child: isSel
                                ? const Text(
                                    "✓",
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  )
                                : null,
                          ),
                          Expanded(
                            child: Text(
                              opt,
                              style: TextStyle(fontSize: 14, color: text),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class UpperCaseTextFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    return TextEditingValue(
      text: newValue.text.toUpperCase(),
      selection: newValue.selection,
    );
  }
}
