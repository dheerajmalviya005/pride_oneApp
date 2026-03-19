import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../../app/routes.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/assets.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../services/pan_service.dart';
import '../../../screens/profile/sub_profile_screens/profile_manager.dart';
import './pan/kyc_completed_view.dart';

class PanCardKyc1Screen extends StatefulWidget {
  const PanCardKyc1Screen({super.key});

  @override
  State<PanCardKyc1Screen> createState() => _PanCardKyc1ScreenState();
}

class _PanCardKyc1ScreenState extends State<PanCardKyc1Screen> {
  final TextEditingController _panCtrl = TextEditingController();
  bool _loading = false;
  final ProfileManager _profileManager = ProfileManager.instance;

  bool get _isKycAlreadyDone => _profileManager.profile?.isKycDone ?? false;

  @override
  void initState() {
    super.initState();
    _profileManager.addListener(_onProfileChanged);
    _profileManager.loadProfile();
  }

  void _onProfileChanged() {
    if (!mounted) return;
    setState(() {});
  }

  @override
  void dispose() {
    _profileManager.removeListener(_onProfileChanged);
    _panCtrl.dispose();
    super.dispose();
  }

  bool _isValidPan(String pan) {
    final regex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    return regex.hasMatch(pan);
  }

  Future<void> _submitPan() async {
    final pan = _panCtrl.text.trim().toUpperCase();

    if (pan.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please enter PAN number")));
      return;
    }

    if (!_isValidPan(pan)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter valid PAN number")),
      );
      return;
    }

    try {
      setState(() => _loading = true);

      final response = await PanService.verifyPan(pan);

      if (!mounted) return;

      Navigator.pushNamed(
        context,
        AppRoutes.panCardKYC2,
        arguments: {"pannumber": pan, "pan_response": response},
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString().replaceAll("Exception: ", ""))),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final isDark = AppColors.isDark(context);
    final inputFill = isDark ? AppColors.darkSurface : Colors.white;
    final inputBorder = isDark ? AppColors.darkBorder : const Color(0xFFE0E0E0);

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
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                if (_isKycAlreadyDone) ...[
                  KycCompletedView(
                    title: "KYC Already Completed",
                    subtitle:
                        "Your KYC has already been verified successfully.",
                  ),
                ] else ...[
                  _StepperRow(brand: brand, text: text),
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
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "PAN Number",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: text,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Please enter your Pan Card Number.",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: subText,
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          width: MediaQuery.of(context).size.width * 0.80,
                          height: 150,
                          child: Image.asset(
                            AppAssets.kycIllustration,
                            fit: BoxFit.contain,
                          ),
                        ),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            "Pan Card number",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: text.withOpacity(0.85),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextField(
                          controller: _panCtrl,
                          keyboardType: TextInputType.text,
                          textCapitalization: TextCapitalization.characters,
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[A-Za-z0-9]"),
                            ),
                            LengthLimitingTextInputFormatter(10),
                            UpperCaseTextFormatter(),
                          ],
                          decoration: InputDecoration(
                            hintText: "Please enter your Pan Card Number.",
                            hintStyle: TextStyle(
                              color: subText,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                            filled: true,
                            fillColor: inputFill,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: inputBorder,
                                width: 1,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(color: brand, width: 1.2),
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                              borderSide: BorderSide(
                                color: inputBorder,
                                width: 1,
                              ),
                            ),
                          ),
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: text,
                          ),
                          cursorColor: brand,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _loading ? null : _submitPan,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: brand,
                              elevation: 0,
                              padding: const EdgeInsets.symmetric(vertical: 12),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            child: _loading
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
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white,
                                    ),
                                  ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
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

class _StepperRow extends StatelessWidget {
  final Color brand;
  final Color text;

  const _StepperRow({required this.brand, required this.text});

  @override
  Widget build(BuildContext context) {
    const inactiveLine = Color(0xFFE0E0E0);
    final isDark = AppColors.isDark(context);

    Widget circle({required String n, required bool active}) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: active
              ? const Color(0xFFFFA500)
              : (isDark ? AppColors.darkSurface : Colors.white),
          shape: BoxShape.circle,
          border: Border.all(
            color: active ? const Color(0xFFFFA500) : const Color(0xFFD0D0D0),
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

    Widget labelFlex(String s, {TextAlign align = TextAlign.center}) {
      return Expanded(
        child: Text(
          s,
          textAlign: align,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted(context),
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
                    color: isDark ? AppColors.darkBorder : inactiveLine,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
              ),
              Positioned.fill(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    circle(n: "1", active: true),
                    circle(n: "2", active: false),
                    // circle(n: "3", active: false),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 2),
       Row(
  children: [
    Expanded(
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          "Pan Card",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.left,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted(context),
          ),
        ),
      ),
    ),
    Expanded(
      child: Align(
        alignment: Alignment.centerRight,
        child: Text(
          "Personal Details",
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          textAlign: TextAlign.right,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: AppColors.textMuted(context),
          ),
        ),
      ),
    ),
  ],
),
      ],
    );
  }
}
