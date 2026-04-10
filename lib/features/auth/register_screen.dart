import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';
import '../../services/auth_service.dart';
import 'package:flutter/gestures.dart';
import 'package:lottie/lottie.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _isLoading = false;
  final AuthService _authService = AuthService();

  bool _agree = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _isWebLayout {
    final w = MediaQuery.of(context).size.width;
    return kIsWeb || w >= 900;
  }

  Future<void> _createAccount() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    final pass = _pass.text.trim();
    final confirm = _confirm.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        pass.isEmpty ||
        confirm.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    if (pass != confirm) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please agree to Terms and Conditions")),
      );
      return;
    }

    try {
      setState(() => _isLoading = true);

      final response = await _authService.register(
        email: email,
        mobile: phone,
        password: pass,
        fullName: name,
        segment: const [],
      );

      print("REGISTER SUCCESS: $response");

      if (!mounted) return;

      Navigator.pushNamed(context, AppRoutes.otpverify, arguments: phone);
    } catch (e) {
      print("REGISTER ERROR: $e");

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final isWeb = _isWebLayout;
    final maxWidth = isWeb ? 560.0 : 420.0;

    final pad = EdgeInsets.symmetric(
      horizontal: isWeb ? 28 : 20,
      vertical: isWeb ? 18 : 20,
    );

    final logoW = isWeb
        ? (size.height * 0.30).clamp(220.0, 320.0)
        : (size.width * 0.52).clamp(170.0, 240.0);

    final gapTop = isWeb ? 8.0 : 34.0;

    Widget logo() {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final String registerImage = isDark
          ? AppAssets.sign
          : AppAssets.frameRegister;

      return SizedBox(
        width: logoW,
        height: logoW,
        child: ClipRect(
          child: Align(
            alignment: Alignment.center,
            widthFactor: 0.72,
            heightFactor: 0.72,
            child: Image.asset(registerImage, fit: BoxFit.contain),
          ),
        ),
      );
    }

    Widget termsRow() {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            InkWell(
              onTap: () => setState(() => _agree = !_agree),
              borderRadius: BorderRadius.circular(12),
              child: Icon(
                _agree ? AppIcons.featherCheckSquare : AppIcons.featherSquare,
                size: 20,
                color: _agree
                    ? AppColors.primary
                    : (isDark
                          ? AppColors.darkMuted2
                          : const Color.fromARGB(255, 220, 225, 233)),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: RichText(
                text: TextSpan(
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? AppColors.darkText : AppColors.lightText,
                  ),
                  children: [
                    const TextSpan(text: "Agree with all the "),
                    TextSpan(
                      text: "Terms and Conditions",
                      style: const TextStyle(
                        decoration: TextDecoration.underline,
                        color: AppColors.primary,
                        fontWeight: FontWeight.w600,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamed(context, AppRoutes.terms);
                        },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    }

    Widget alreadyAccount() {
      return InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.login),
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.only(bottom: 2),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.primary, width: 1),
            ),
          ),
          child: const Text(
            "I already have an account",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    Widget form() {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: gapTop),
            Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 260),
                child: Builder(
                  builder: (context) {
                    final isDark =
                        Theme.of(context).brightness == Brightness.dark;

                    final String image = isDark
                        ? AppAssets.sign
                        : AppAssets.frameRegister;

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Image.asset(AppAssets.wele, fit: BoxFit.contain),

                        const SizedBox(height: 8),

                        // 2. Text (dark/light)
                        Text(
                          "SignUp Now!",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: isDark ? Colors.white : Colors.black,
                          ),
                        ),

                        const SizedBox(height: 12),

                        // 3. Lottie (same for both)
                        Lottie.network(
                          'https://lottie.host/48c95775-e41f-4eb5-a961-5a4d578b1ad0/lMobLrcuqO.json',
                          fit: BoxFit.contain,
                          repeat: true,
                          animate: true,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ),
            const SizedBox(height: 16),

            AppTextField(
              label: "Name",
              hintText: "Enter your name...",
              icon: AppIcons.featherUser,
              controller: _name,
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Email Address",
              hintText: "Enter your email address...",
              icon: AppIcons.featherMail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Phone Number",
              hintText: "Enter your phone number...",
              icon: AppIcons.featherPhone,
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Password",
              hintText: "Enter your password...",
              icon: AppIcons.featherLock,
              controller: _pass,
              isPassword: true,
            ),

            const SizedBox(height: 12),

            // Confirm Password
            AppTextField(
              label: "Confirm Password",
              hintText: "Confirm your password...",
              icon: AppIcons.featherLock,
              controller: _confirm,
              isPassword: true, // ✅ bas itna
            ),

            const SizedBox(height: 10),

            termsRow(),

            const SizedBox(height: 10),

            AppButton(
              title: _isLoading ? "Please wait..." : "Create Account",
              onPressed: _isLoading ? null : _createAccount,
            ),

            const SizedBox(height: 10),

            Center(child: alreadyAccount()),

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
            padding: pad,
            child: Center(
              // ✅ Web: no scroll (unless really small height)
              child: isWeb
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final needScroll =
                            constraints.maxHeight < 760; // ✅ threshold
                        final child = needScroll
                            ? SingleChildScrollView(child: form())
                            : form();

                        return ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: child,
                        );
                      },
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Center(child: form()),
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
