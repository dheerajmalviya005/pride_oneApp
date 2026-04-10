import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../app/routes.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../services/auth_service.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import 'package:lottie/lottie.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  // Normal login
  final TextEditingController _identifier = TextEditingController();
  final TextEditingController _pass = TextEditingController();

  // OTP login single identifier
  final TextEditingController _otpIdentifier = TextEditingController();

  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );

  final List<FocusNode> _otpFocusNodes = List.generate(4, (_) => FocusNode());

  final AuthService _authService = AuthService();

  bool _loading = false;
  bool _isOtpMode = false;
  bool _otpSent = false;
  String _error = "";

  String get _otp => _otpControllers.map((e) => e.text.trim()).join();
  String _extractReadableError(dynamic error) {
    String message = error.toString().trim();

    if (message.startsWith("Exception:")) {
      message = message.replaceFirst("Exception:", "").trim();
    }

    if (message.startsWith("{") && message.endsWith("}")) {
      message = message.substring(1, message.length - 1).trim();
    }

    message = message.replaceAll("{", "").replaceAll("}", "").trim();

    // Common API style cleanup
    if (message.contains("message:")) {
      final match = RegExp(r'message:\s*([^,}]+)').firstMatch(message);
      if (match != null && match.groupCount >= 1) {
        message = match.group(1)?.trim() ?? message;
      }
    }

    if (message.contains("detail:")) {
      final match = RegExp(r'detail:\s*([^,}]+)').firstMatch(message);
      if (match != null && match.groupCount >= 1) {
        message = match.group(1)?.trim() ?? message;
      }
    }

    if (message.contains("error:")) {
      final match = RegExp(r'error:\s*([^,}]+)').firstMatch(message);
      if (match != null && match.groupCount >= 1) {
        message = match.group(1)?.trim() ?? message;
      }
    }

    message = message.replaceAll('"', '').replaceAll("'", "").trim();

    if (message.isEmpty) {
      return "Something went wrong. Please try again.";
    }

    return message;
  }

  void _setError(dynamic error) {
    if (!mounted) return;
    setState(() => _error = _extractReadableError(error));
  }

  @override
  void dispose() {
    _identifier.dispose();
    _pass.dispose();
    _otpIdentifier.dispose();

    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }

    super.dispose();
  }

  bool _isValidEmail(String value) {
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    return emailRegex.hasMatch(value.trim());
  }

  bool _isValidMobile(String value) {
    final mobileRegex = RegExp(r'^\d{10}$');
    return mobileRegex.hasMatch(value.trim());
  }

  bool _isValidIdentifier(String value) {
    return _isValidEmail(value) || _isValidMobile(value);
  }

  bool _validateNormalLogin() {
    final id = _identifier.text.trim();
    final password = _pass.text.trim();

    if (id.isEmpty) {
      setState(() => _error = "Please enter email or mobile number.");
      return false;
    }

    if (!_isValidIdentifier(id)) {
      setState(
        () => _error = "Please enter valid email or 10 digit mobile number.",
      );
      return false;
    }

    if (password.isEmpty) {
      setState(() => _error = "Please enter password.");
      return false;
    }

    setState(() => _error = "");
    return true;
  }

  bool _validateOtpRequest() {
    final id = _otpIdentifier.text.trim();

    if (id.isEmpty) {
      setState(() => _error = "Please enter email or mobile number.");
      return false;
    }

    if (!_isValidIdentifier(id)) {
      setState(
        () => _error = "Please enter valid email or 10 digit mobile number.",
      );
      return false;
    }

    setState(() => _error = "");
    return true;
  }

  bool _validateOtpVerify() {
    final id = _otpIdentifier.text.trim();

    if (id.isEmpty) {
      setState(() => _error = "Please enter email or mobile number.");
      return false;
    }

    if (!_isValidIdentifier(id)) {
      setState(
        () => _error = "Please enter valid email or 10 digit mobile number.",
      );
      return false;
    }

    if (_otp.length != 4) {
      setState(() => _error = "Please enter 4 digit OTP.");
      return false;
    }

    setState(() => _error = "");
    return true;
  }

  Future<void> _login() async {
    if (!_validateNormalLogin()) return;

    try {
      setState(() => _loading = true);

      final response = await _authService.login(
        identifier: _identifier.text.trim(),
        password: _pass.text.trim(),
      );

      print("LOGIN SUCCESS: $response");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login successful"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.mainNav,
        (route) => false,
      );
    } catch (e) {
      _setError(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _sendOtp() async {
    if (!_validateOtpRequest()) return;

    try {
      setState(() => _loading = true);

      final response = await _authService.sendLoginOtp(
        identifier: _otpIdentifier.text.trim(),
      );

      print("SEND OTP SUCCESS: $response");

      if (!mounted) return;

      setState(() {
        _otpSent = true;
        _error = "";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("OTP sent successfully"),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      _setError(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Future<void> _verifyOtpLogin() async {
    if (!_validateOtpVerify()) return;

    try {
      setState(() => _loading = true);

      TextInput.finishAutofillContext(shouldSave: false);

      final response = await _authService.verifyLoginOtp(
        identifier: _otpIdentifier.text.trim(),
        otp: _otp,
      );

      print("VERIFY OTP SUCCESS: $response");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Login successful"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.mainNav,
        (route) => false,
      );
    } catch (e) {
      _setError(e);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  void _clearOtpBoxes() {
    for (final c in _otpControllers) {
      c.clear();
    }
  }

  void _toggleLoginMode() {
    setState(() {
      _isOtpMode = !_isOtpMode;
      _otpSent = false;
      _error = "";
      _pass.clear();
      _otpIdentifier.clear();
      _clearOtpBoxes();
    });
  }

  void _onOtpChanged(int i, String v) {
    final digits = v.replaceAll(RegExp(r'[^0-9]'), '');

    if (digits.isEmpty) {
      _otpControllers[i].text = '';
      setState(() {});
      return;
    }

    // OTP autofill / paste support
    if (digits.length > 1) {
      _fillOtpFromString(digits);
      return;
    }

    _otpControllers[i].text = digits;
    _otpControllers[i].selection = TextSelection.fromPosition(
      TextPosition(offset: _otpControllers[i].text.length),
    );

    if (i < _otpControllers.length - 1) {
      FocusScope.of(context).requestFocus(_otpFocusNodes[i + 1]);
    } else {
      FocusScope.of(context).unfocus();
    }

    if (_error.isNotEmpty) {
      setState(() => _error = "");
    } else {
      setState(() {});
    }
  }

  void _fillOtpFromString(String value) {
    final digits = value.replaceAll(RegExp(r'[^0-9]'), '');

    for (int i = 0; i < _otpControllers.length; i++) {
      _otpControllers[i].text = i < digits.length ? digits[i] : '';
    }

    if (digits.length >= 4) {
      FocusScope.of(context).unfocus();
    } else if (digits.isNotEmpty) {
      FocusScope.of(context).requestFocus(_otpFocusNodes[digits.length]);
    }

    if (mounted) {
      setState(() => _error = "");
    }
  }

  void _handleOtpBackspace(int index) {
    if (_otpControllers[index].text.isNotEmpty) {
      _otpControllers[index].clear();
      setState(() {});
      return;
    }

    if (index > 0) {
      _otpControllers[index - 1].clear();
      FocusScope.of(context).requestFocus(_otpFocusNodes[index - 1]);
      setState(() {});
    }
  }

  Widget _otpBox({
    required BuildContext context,
    required int index,
    required bool isWeb,
  }) {
    final borderColor = AppColors.border(context);
    final fillColor = AppColors.surface(context);
    final textColor = AppColors.text(context);

    return SizedBox(
      width: isWeb ? 54 : 48,
      height: isWeb ? 54 : 48,
      child: RawKeyboardListener(
        focusNode: FocusNode(),
        onKey: (event) {
          if (event is RawKeyDownEvent &&
              event.logicalKey == LogicalKeyboardKey.backspace) {
            _handleOtpBackspace(index);
          }
        },
        child: TextFormField(
          controller: _otpControllers[index],
          focusNode: _otpFocusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          textInputAction: index == 3
              ? TextInputAction.done
              : TextInputAction.next,
          maxLength: 4,
          autofillHints: const [AutofillHints.oneTimeCode],
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
          decoration: InputDecoration(
            counterText: "",
            filled: true,
            fillColor: fillColor,
            contentPadding: EdgeInsets.zero,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: borderColor, width: 1),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(
                color: AppColors.primary,
                width: 1.4,
              ),
            ),
          ),
          onChanged: (v) => _onOtpChanged(index, v),
          cursorColor: AppColors.primary,
        ),
      ),
    );
  }

  Widget _errorBox() {
    if (_error.isEmpty) return const SizedBox.shrink();

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 10, bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFFEF2F2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFDC2626), width: 1),
      ),
      child: Row(
        children: [
          Icon(
            AppIcons.featherAlertCircle,
            size: 18,
            color: const Color(0xFFDC2626),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              _error,
              style: const TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: 14,
                color: Color(0xFFDC2626),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNormalLoginFields(double gapBetweenFields) {
    return Column(
      children: [
        AppTextField(
          label: "Email / Mobile Number",
          hintText: "Enter email or mobile number...",
          icon: AppIcons.featherMail,
          controller: _identifier,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) {
            if (_error.isNotEmpty) {
              setState(() => _error = "");
            }
          },
        ),
        SizedBox(height: gapBetweenFields),
        AppTextField(
          label: "Password",
          hintText: "Enter your password...",
          icon: AppIcons.featherLock,
          controller: _pass,
          isPassword: true,
          onChanged: (_) {
            if (_error.isNotEmpty) {
              setState(() => _error = "");
            }
          },
        ),
      ],
    );
  }

  Widget _buildOtpLoginFields(double gapBetweenFields, bool isWeb) {
    return Column(
      children: [
        AppTextField(
          label: "Email / Mobile Number",
          hintText: "Enter email or mobile number...",
          icon: AppIcons.featherMail,
          controller: _otpIdentifier,
          keyboardType: TextInputType.emailAddress,
          onChanged: (_) {
            if (_error.isNotEmpty) {
              setState(() => _error = "");
            }
          },
        ),
        if (_otpSent) ...[
          const SizedBox(height: 16),
          AutofillGroup(
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: List.generate(
                4,
                (i) => _otpBox(context: context, index: i, isWeb: isWeb),
              ),
            ),
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final bool isWeb = kIsWeb || size.width >= 900;
    final double maxWidth = isWeb ? 520 : 420;
    final EdgeInsets pagePad = EdgeInsets.symmetric(
      horizontal: isWeb ? 28 : 20,
      vertical: isWeb ? 18 : 20,
    );

    final double gapBetweenFields = isWeb ? 10 : 12;

    Widget content() {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 28),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // 1. Image
                    Image.asset(AppAssets.wele, fit: BoxFit.contain),

                    const SizedBox(height: 8),

                    // 2. Text
                    const Text(
                      "Welcome back !",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    // 3. Lottie
                   Lottie.asset(
  'assets/lottie/login_anim.json',
  fit: BoxFit.contain,
  repeat: true,
  animate: true,
)
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),

            if (!_isOtpMode)
              _buildNormalLoginFields(gapBetweenFields)
            else
              _buildOtpLoginFields(gapBetweenFields, isWeb),

            _errorBox(),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                InkWell(
                  onTap: _toggleLoginMode,
                  child: Container(
                    margin: const EdgeInsets.only(top: 8),
                    padding: const EdgeInsets.only(bottom: 2),
                    decoration: const BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: AppColors.primary, width: 1),
                      ),
                    ),
                    child: Text(
                      _isOtpMode ? "Login With Password" : "Login With OTP",
                      style: const TextStyle(
                        color: AppColors.primary,
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                if (!_isOtpMode)
                  InkWell(
                    onTap: () {
                      Navigator.pushNamed(context, AppRoutes.forgot);
                    },
                    child: Container(
                      margin: const EdgeInsets.only(top: 8),
                      padding: const EdgeInsets.only(bottom: 2),
                      decoration: const BoxDecoration(
                        border: Border(
                          bottom: BorderSide(
                            color: AppColors.primary,
                            width: 1,
                          ),
                        ),
                      ),
                      child: const Text(
                        "Forgot Password",
                        style: TextStyle(
                          color: AppColors.primary,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(height: 14),

            AppButton(
              title: _loading
                  ? "Please wait..."
                  : !_isOtpMode
                  ? "Sign In"
                  : !_otpSent
                  ? "Continue"
                  : "Verify OTP",
              onPressed: _loading
                  ? null
                  : () async {
                      if (!_isOtpMode) {
                        await _login();
                      } else if (!_otpSent) {
                        await _sendOtp();
                      } else {
                        await _verifyOtpLogin();
                      }
                    },
            ),

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: () {
                  Navigator.pushNamed(context, AppRoutes.register);
                },
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppColors.primary, width: 1),
                  shape: const StadiumBorder(),
                  padding: const EdgeInsets.symmetric(
                    vertical: 12,
                    horizontal: 10,
                  ),
                ),
                child: const Text(
                  "Create New Account",
                  style: TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ),
            ),

            SizedBox(height: isWeb ? 0 : 12),
          ],
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: SafeArea(
          child: Padding(
            padding: pagePad,
            child: Center(
              child: isWeb
                  ? content()
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Center(child: content()),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ),
      ),
    );
  }
}
