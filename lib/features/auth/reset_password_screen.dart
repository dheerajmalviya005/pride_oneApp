import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';

class ResetPasswordScreen extends StatefulWidget {
  const ResetPasswordScreen({super.key});

  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  final bool _hidePass = true;
  final bool _hideConfirm = true;

  String _error = "";

  @override
  void dispose() {
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool _validate() {
    final p = _pass.text.trim();
    final c = _confirm.text.trim();

    if (p.isEmpty || c.isEmpty) {
      setState(() => _error = "Please fill both fields.");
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
            SizedBox(
              width: imageW,
              height: imageW,
              child: Image.asset(AppAssets.framereset, fit: BoxFit.contain),
            ),

            const SizedBox(height: 14),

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

            Text(
              "Create a new password and confirm it to continue.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                color: AppColors.textMuted(context),
              ),
            ),

            const SizedBox(height: 20),

            AppTextField(
              label: "Password",
              hintText: "Enter new password...",
              icon: AppIcons.featherLock,
              controller: _pass,
              isPassword: true,
              obscureText: _hidePass,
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
              obscureText: _hideConfirm,
              onChanged: (_) {
                if (_error.isNotEmpty) _validate();
              },
            ),

            errorBox(),

            const SizedBox(height: 6),

            // ✅ Button
            AppButton(
              title: "Continue",
              onPressed: () {
                final ok = _validate();
                if (!ok) return;
                Navigator.pushNamed(context, AppRoutes.passwordsent);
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
