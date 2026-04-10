import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';
import '../../services/auth_service.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:lottie/lottie.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _identifier = TextEditingController();
  final AuthService _authService = AuthService();

  String _error = "";
  bool _loading = false;

  @override
  void dispose() {
    _identifier.dispose();
    super.dispose();
  }

  bool _validateIdentifier(String v) {
    final value = v.trim();

    if (value.isEmpty) {
      setState(() => _error = "Please enter email or mobile number.");
      return false;
    }

    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    final mobileRegex = RegExp(r'^\d{10}$');

    final isEmail = emailRegex.hasMatch(value);
    final isMobile = mobileRegex.hasMatch(value);

    if (!isEmail && !isMobile) {
      setState(() => _error = "Enter a valid email or 10 digit mobile number.");
      return false;
    }

    setState(() => _error = "");
    return true;
  }

  Future<void> _continue() async {
    final value = _identifier.text.trim();

    final ok = _validateIdentifier(value);
    if (!ok) return;

    try {
      setState(() => _loading = true);

      final response = await _authService.forgotPassword(identifier: value);

      print("FORGOT PASSWORD SUCCESS: $response");

      if (!mounted) return;

      Navigator.pushNamed(context, AppRoutes.resetpassword, arguments: value);
    } catch (e) {
      print("FORGOT PASSWORD ERROR: $e");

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

  Future<void> _openWebsite() async {
    final Uri url = Uri.parse("https://pridecons.com/");

    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Could not open website")));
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
        ? (size.height * 0.24).clamp(180.0, 260.0)
        : (size.width * 0.50).clamp(160.0, 220.0);

    final bgColor = AppColors.surface(context);

    Widget errorBox() {
      if (_error.isEmpty) return const SizedBox.shrink();

      return Container(
        width: double.infinity,
        height: 40,
        margin: const EdgeInsets.only(top: 8, bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFFEF2F2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: const Color(0xFFDC2626), width: 1),
        ),
        child: Row(
          children: [
            Icon(
              AppIcons.featherAlertCircle,
              size: 16,
              color: const Color(0xFFDC2626),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _error,
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                  height: 20 / 14,
                  letterSpacing: -0.6,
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
              "Forgot Password",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 8),
            Center(
              
              child: SizedBox(
                width: imageW,
                height: imageW,
                child: Lottie.network(
                  'https://lottie.host/88afc6c6-f3a6-4fa4-8945-76d32b88efe9/opqSMoeJok.json',
                  fit: BoxFit.contain,
                  repeat: true,
                  animate: true,
                ),
              ),
            ),
            const SizedBox(height: 18),
            
            Text(
              "Please enter your email address or mobile number to reset your password.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted(context),
              ),
            ),
            const SizedBox(height: 20),
            AppTextField(
              hintText: "Enter email or mobile number...",
              icon: AppIcons.featherMail,
              controller: _identifier,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) {
                if (_error.isNotEmpty) _validateIdentifier(v);
              },
            ),
            errorBox(),
            AppButton(
              title: _loading ? "Please wait..." : "Continue",
              onPressed: _loading ? null : _continue,
            ),
            const SizedBox(height: 20),
            Text(
              "Don’t remember your email?\nContact us at",
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted(context),
              ),
            ),
            const SizedBox(height: 6),
            InkWell(
              onTap: _openWebsite,
              child: const Text(
                "https://pridecons.com",
                style: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                  decoration: TextDecoration.underline,
                ),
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
