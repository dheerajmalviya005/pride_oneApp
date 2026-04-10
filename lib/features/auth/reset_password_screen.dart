import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';
import '../../services/auth_service.dart';
import 'package:lottie/lottie.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final List<TextEditingController> _otpControllers = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _otpFocusNodes = List.generate(4, (_) => FocusNode());

  final _pass = TextEditingController();
  final _confirm = TextEditingController();
  final AuthService _authService = AuthService();

  String _error = "";
  bool _loading = false;

  String get _otp => _otpControllers.map((e) => e.text.trim()).join();

  @override
  void dispose() {
    for (final c in _otpControllers) {
      c.dispose();
    }
    for (final f in _otpFocusNodes) {
      f.dispose();
    }
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  void _onOtpChanged(int i, String v) {
    final digit = v.replaceAll(RegExp(r'[^0-9]'), '');

    if (digit.isEmpty) {
      _otpControllers[i].text = '';
      setState(() {});
      return;
    }

    _otpControllers[i].text = digit.substring(digit.length - 1);
    _otpControllers[i].selection = TextSelection.fromPosition(
      TextPosition(offset: _otpControllers[i].text.length),
    );

    if (i < 3) {
      FocusScope.of(context).requestFocus(_otpFocusNodes[i + 1]);
    } else {
      FocusScope.of(context).unfocus();
    }

    if (_error.isNotEmpty) {
      _validate();
    }

    setState(() {});
  }

  KeyEventResult _onOtpKey(int i, KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.backspace) {
      if (_otpControllers[i].text.isEmpty && i > 0) {
        FocusScope.of(context).requestFocus(_otpFocusNodes[i - 1]);
        _otpControllers[i - 1].clear();

        if (_error.isNotEmpty) {
          _validate();
        }

        setState(() {});
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  bool _validate() {
    final otp = _otp;
    final p = _pass.text.trim();
    final c = _confirm.text.trim();

    if (otp.length != 4) {
      setState(() => _error = "Please enter 4 digit OTP.");
      return false;
    }

    if (p.isEmpty || c.isEmpty) {
      setState(() => _error = "Please fill both password fields.");
      return false;
    }

    if (p.length < 6) {
      setState(() => _error = "Password must be at least 6 characters.");
      return false;
    }

    if (p != c) {
      setState(() => _error = "Passwords do not match.");
      return false;
    }

    setState(() => _error = "");
    return true;
  }

  String _extractErrorMessage(dynamic error) {
    final raw = error.toString().trim();

    debugPrint("RAW RESET PASSWORD ERROR: $raw");

    if (error is Map) {
      if (error['detail'] != null &&
          error['detail'].toString().trim().isNotEmpty) {
        return error['detail'].toString().trim();
      }
      if (error['message'] != null &&
          error['message'].toString().trim().isNotEmpty) {
        return error['message'].toString().trim();
      }
      if (error['error'] != null &&
          error['error'].toString().trim().isNotEmpty) {
        return error['error'].toString().trim();
      }
    }

    final detailMatch = RegExp(r'detail:\s*([^}]+)').firstMatch(raw);
    if (detailMatch != null) {
      return detailMatch.group(1)?.trim() ?? "Something went wrong";
    }

    final messageMatch = RegExp(r'message:\s*([^}]+)').firstMatch(raw);
    if (messageMatch != null) {
      return messageMatch.group(1)?.trim() ?? "Something went wrong";
    }

    return raw.isEmpty ? "Something went wrong" : raw;
  }

  void _showBottomMessage(
    String message, {
    bool isError = true,
  }) {
    final messenger = ScaffoldMessenger.of(context);

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 14,
            color: Colors.white,
          ),
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
        backgroundColor: isError ? const Color(0xFFDC2626) : Colors.green,
      ),
    );
  }

  Future<void> _continue() async {
    print("========== _continue CALLED ==========");

    final ok = _validate();
    if (!ok) return;

    final identifier = ModalRoute.of(context)?.settings.arguments as String?;

    print("IDENTIFIER: $identifier");

    if (identifier == null || identifier.trim().isEmpty) {
      setState(() => _error = "Phone number not found.");
      return;
    }

    final value = identifier.trim();
    final isMobile = RegExp(r'^\d{8,15}$').hasMatch(value);

    print("IS MOBILE: $isMobile");
    print("OTP: $_otp");
    print("NEW PASSWORD: ${_pass.text.trim()}");

    if (!isMobile) {
      setState(() {
        _error =
            "Reset password API requires phone number. Please use mobile number in forgot password.";
      });
      return;
    }

    try {
      setState(() => _loading = true);

      final response = await _authService.resetPassword(
        phoneNumber: value,
        otp: _otp,
        newPassword: _pass.text.trim(),
      );

      print("RESET PASSWORD SUCCESS: $response");

      if (!mounted) return;

      _showBottomMessage(
        "Password reset successfully",
        isError: false,
      );

      Future.delayed(const Duration(milliseconds: 500), () {
        if (!mounted) return;
        Navigator.pushNamed(context, AppRoutes.login);
      });
    } catch (e) {
      print("RESET PASSWORD ERROR: $e");

      if (!mounted) return;

      final message = _extractErrorMessage(e);

      setState(() {
        _error = message;
      });

      _showBottomMessage(message, isError: true);
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  Widget _otpBox({
    required BuildContext context,
    required int index,
    required bool isWebLayout,
  }) {
    final isDark = AppColors.isDark(context);
    final borderColor = AppColors.border(context);
    final fillColor = AppColors.surface(context);
    final textColor = AppColors.text(context);

    return SizedBox(
      width: isWebLayout ? 54 : 48,
      height: isWebLayout ? 54 : 48,
      child: KeyboardListener(
        focusNode: FocusNode(skipTraversal: true),
        onKeyEvent: (e) => _onOtpKey(index, e),
        child: TextFormField(
          controller: _otpControllers[index],
          focusNode: _otpFocusNodes[index],
          textAlign: TextAlign.center,
          keyboardType: TextInputType.number,
          textInputAction: index == 3
              ? TextInputAction.done
              : TextInputAction.next,
          maxLength: 1,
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
              borderSide: BorderSide(color: AppColors.primary, width: 1.4),
            ),
          ),
          onChanged: (v) => _onOtpChanged(index, v),
          cursorColor: isDark ? AppColors.white : AppColors.primary,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final bool isWebLayout = kIsWeb || size.width >= 900;
    final double maxWidth = isWebLayout ? 520 : double.infinity;

    final EdgeInsets pad = EdgeInsets.symmetric(
      horizontal: isWebLayout ? 28 : 20,
      vertical: isWebLayout ? 18 : 20,
    );

    final double imageW = isWebLayout
        ? (size.height * 0.26).clamp(190.0, 280.0)
        : (size.width * 0.60).clamp(170.0, 240.0);

    Widget errorBox() {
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

    Widget body() {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Reset Password",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
                width: imageW,
                height: imageW,
                child: Lottie.network(
                  'https://lottie.host/437df089-449b-4f8c-a493-382f44ce75d0/YcFZ4ySfjm.json',
                  fit: BoxFit.contain,
                  repeat: true,
                  animate: true,
                ),
              ),
            const SizedBox(height: 14),
            
            Text(
              "Enter OTP, create a new password and confirm it to continue.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted(context),
              ),
            ),
            const SizedBox(height: 20),

            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: List.generate(
                4,
                (i) => _otpBox(
                  context: context,
                  index: i,
                  isWebLayout: isWebLayout,
                ),
              ),
            ),

            const SizedBox(height: 16),

            AppTextField(
              label: "Password",
              hintText: "Enter new password...",
              icon: AppIcons.featherLock,
              controller: _pass,
              isPassword: true,
              onChanged: (_) {
                if (_error.isNotEmpty) _validate();
              },
            ),

            const SizedBox(height: 12),

            AppTextField(
              label: "Confirm Password",
              hintText: "Confirm new password...",
              icon: AppIcons.featherLock,
              controller: _confirm,
              isPassword: true,
              onChanged: (_) {
                if (_error.isNotEmpty) _validate();
              },
            ),

            errorBox(),

            const SizedBox(height: 6),

            AppButton(
              title: _loading ? "Please wait..." : "Continue",
              onPressed: _loading
                  ? null
                  : () async {
                      await _continue();
                    },
            ),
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
            padding: pad,
            child: Center(
              child: isWebLayout
                  ? ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false, overscroll: false),
                      child: SingleChildScrollView(child: body()),
                    )
                  : SingleChildScrollView(
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      child: Center(child: body()),
                    ),
            ),
          ),
        ),
      ),
    );
  }
}