// lib/features/auth/otp_verify_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_button.dart';
import '../../app/routes.dart';

class OtpVerifyScreen extends StatefulWidget {
  const OtpVerifyScreen({super.key});

  @override
  State<OtpVerifyScreen> createState() => _OtpVerifyScreenState();
}

class _OtpVerifyScreenState extends State<OtpVerifyScreen> {
  final List<TextEditingController> _c = List.generate(
    6,
    (_) => TextEditingController(),
  );
  final List<FocusNode> _f = List.generate(6, (_) => FocusNode());

  bool _loading = false;

  @override
  void dispose() {
    for (final x in _c) {
      x.dispose();
    }
    for (final x in _f) {
      x.dispose();
    }
    super.dispose();
  }

  String get _otp => _c.map((e) => e.text.trim()).join();

  void _onChanged(int i, String v) {
    // keep only last digit
    final digit = v.replaceAll(RegExp(r'[^0-9]'), '');
    if (digit.isEmpty) {
      _c[i].text = '';
      return;
    }
    _c[i].text = digit.substring(digit.length - 1);
    _c[i].selection = TextSelection.fromPosition(
      TextPosition(offset: _c[i].text.length),
    );

    if (i < 5) {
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
    if (code.length != 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter 6 digit OTP.")),
      );
      return;
    }

    setState(() => _loading = true);

    await Future.delayed(const Duration(milliseconds: 800));

    setState(() => _loading = false);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("OTP Verified: $code"),
        backgroundColor: Colors.green,
        duration: const Duration(seconds: 1),
      ),
    );

    await Future.delayed(const Duration(milliseconds: 1100));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.resetpassword);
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
            textInputAction: index == 5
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
            // ✅ image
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
              "We have sent a 6-digit code to your email/phone.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted(context),
              ),
            ),

            const SizedBox(height: 18),

            // ✅ 6 OTP fields
            Wrap(
              spacing: 10,
              runSpacing: 10,
              alignment: WrapAlignment.center,
              children: List.generate(6, (i) => otpBox(index: i)),
            ),

            const SizedBox(height: 18),

            // ✅ Resend row
            Row(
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
                  onTap: () {
                    // TODO: resend OTP API
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text("OTP resent (demo)")),
                    );
                  },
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
            ),

            const SizedBox(height: 18),

            // ✅ Verify button (custom)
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
