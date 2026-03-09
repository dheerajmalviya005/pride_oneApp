import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_button.dart';
import '../../app/routes.dart';
import '../../services/auth_service.dart';

class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({super.key});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final List<TextEditingController> _c = List.generate(
    4,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _f = List.generate(4, (_) => FocusNode());

  final AuthService _authService = AuthService();

  bool _loading = false;
  Timer? _timer;
  int _secondsRemaining = 60;

  bool get _canResend => _secondsRemaining == 0;
  String get _otp => _c.map((e) => e.text.trim()).join();

  @override
  void initState() {
    super.initState();
    _startTimer();
  }

  void _startTimer() {
    _timer?.cancel();
    _secondsRemaining = 60;

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        timer.cancel();
      }
    });
  }

  Future<void> _resendOtp() async {
    final phoneNumber = ModalRoute.of(context)?.settings.arguments as String?;

    if (phoneNumber == null || phoneNumber.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Phone number not found.")));
      return;
    }

    try {
      setState(() => _loading = true);

      final response = await _authService.sendOtp(phoneNumber: phoneNumber);

      print("RESEND OTP SUCCESS: $response");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("OTP resent successfully")));

      _startTimer();
    } catch (e) {
      print("RESEND OTP ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  void dispose() {
    _timer?.cancel();

    for (final x in _c) {
      x.dispose();
    }
    for (final x in _f) {
      x.dispose();
    }
    super.dispose();
  }

  void _onChanged(int i, String v) {
    final digit = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.isEmpty) {
      _c[i].text = '';
      return;
    }

    _c[i].text = digit.substring(digit.length - 1);
    _c[i].selection = TextSelection.fromPosition(
      TextPosition(offset: _c[i].text.length),
    );

    if (i < 3) {
      FocusScope.of(context).requestFocus(_f[i + 1]);
    } else {
      FocusScope.of(context).unfocus();
    }
    setState(() {});
  }

  KeyEventResult _onKey(int i, KeyEvent e) {
    if (e is KeyDownEvent && e.logicalKey == LogicalKeyboardKey.backspace) {
      if (_c[i].text.isEmpty && i > 0) {
        FocusScope.of(context).requestFocus(_f[i - 1]);
        _c[i - 1].clear();
        setState(() {});
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  Future<void> _verify() async {
    final code = _otp;
    final phoneNumber = ModalRoute.of(context)?.settings.arguments as String?;

    if (phoneNumber == null || phoneNumber.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Phone number not found.")));
      return;
    }

    if (code.length != 4) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter 4 digit OTP.")),
      );
      return;
    }

    try {
      setState(() => _loading = true);

      final response = await _authService.verifyOtp(
        phoneNumber: phoneNumber,
        otp: code,
      );

      print("OTP VERIFY SUCCESS: $response");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("OTP verified successfully"),
          backgroundColor: Colors.green,
        ),
      );

      Navigator.pushReplacementNamed(context, AppRoutes.mainNav);
    } catch (e) {
      print("OTP VERIFY ERROR: $e");

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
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
        ? (size.height * 0.28).clamp(220.0, 320.0)
        : (size.width * 0.62).clamp(200.0, 280.0);

    final bgColor = AppColors.surface(context);

    Widget otpBox({required int index}) {
      final isDark = AppColors.isDark(context);
      final borderColor = AppColors.border(context);
      final fillColor = AppColors.surface(context);
      final textColor = AppColors.text(context);

      return SizedBox(
        width: isWebLayout ? 54 : 48,
        height: isWebLayout ? 54 : 48,
        child: KeyboardListener(
          focusNode: FocusNode(skipTraversal: true),
          onKeyEvent: (e) => _onKey(index, e),
          child: TextFormField(
            controller: _c[index],
            focusNode: _f[index],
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
            onChanged: (v) => _onChanged(index, v),
            cursorColor: isDark ? AppColors.white : AppColors.primary,
          ),
        ),
      );
    }

    Widget body() {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Center(
              child: SizedBox(
                width: imageW,
                height: imageW,
                child: Image.asset(AppAssets.frameotp, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              "Enter OTP",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              "We have sent a 4-digit code to your email/phone.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted(context),
              ),
            ),
            const SizedBox(height: 18),
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: List.generate(4, (i) => otpBox(index: i)),
            ),
            const SizedBox(height: 18),
            _canResend
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Didn’t receive code? ",
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textMuted(context),
                        ),
                      ),
                      InkWell(
                        onTap: _loading ? null : _resendOtp,
                        child: const Text(
                          "Resend",
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  )
                : Text(
                    "Resend OTP in 00:${_secondsRemaining.toString().padLeft(2, '0')}",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted(context),
                    ),
                  ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: AppButton(
                title: "Verify OTP",
                onPressed: _loading ? null : _verify,
                loading: _loading,
              ),
            ),
          ],
        ),
      );
    }

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        color: bgColor,
        child: SafeArea(
          child: Padding(
            padding: pad,
            child: Center(
              child: isWebLayout
                  ? ScrollConfiguration(
                      behavior: ScrollConfiguration.of(
                        context,
                      ).copyWith(scrollbars: false),
                      child: body(),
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
