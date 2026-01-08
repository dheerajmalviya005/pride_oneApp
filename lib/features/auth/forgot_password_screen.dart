import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _email = TextEditingController();
  String _error = "";

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  bool _validateEmail(String v) {
    final email = v.trim();
    final emailRegex = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
    if (!emailRegex.hasMatch(email)) {
      setState(() => _error = "Invalid email address!");
      return false;
    }
    setState(() => _error = "");
    return true;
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
            Center(
              child: SizedBox(
                width: imageW,
                height: imageW,
                child: Image.asset(AppAssets.lockLogo, fit: BoxFit.contain),
              ),
            ),

            const SizedBox(height: 18),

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

            Text(
              "Please enter your email address to reset your password.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted(context),
              ),
            ),

            const SizedBox(height: 20),

            AppTextField(
              hintText: "Enter your email address...",
              icon: AppIcons.featherMail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              onChanged: (v) {
                if (_error.isNotEmpty) _validateEmail(v);
              },
            ),

            errorBox(),

            AppButton(
              title: "Continue",
              onPressed: () {
                final ok = _validateEmail(_email.text);
                if (!ok) return;
                Navigator.pushNamed(context, AppRoutes.otpverify);
              },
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
              onTap: () {},
              child: const Text(
                "help@prideone.com",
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
