import 'package:flutter/material.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';
import 'package:flutter/foundation.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _pass = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    _pass.dispose();
    super.dispose();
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
                child: AspectRatio(
                  aspectRatio: 1,
                  child: Image.asset(AppAssets.frameLogin, fit: BoxFit.contain),
                ),
              ),
            ),
            const SizedBox(height: 28),

            // ✅ Email
            AppTextField(
              label: "Email Address",
              hintText: "Enter your email address...",
              icon: AppIcons.featherMail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),

            SizedBox(height: gapBetweenFields),

            // ✅ Password
            AppTextField(
              label: "Password",
              hintText: "Enter your password...",
              icon: AppIcons.featherLock,
              controller: _pass,
              isPassword: true,
            ),

            // ✅ Forgot Password (right aligned)
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: () {
                  Navigator.pushNamed(context, AppRoutes.forgot);
                },
                child: Container(
                  margin: const EdgeInsets.only(top: 8),
                  padding: const EdgeInsets.only(bottom: 2),
                  decoration: const BoxDecoration(
                    border: Border(
                      bottom: BorderSide(color: AppColors.primary, width: 1),
                    ),
                  ),
                  child: const Text(
                    "Forgot Password",
                    style: TextStyle(
                      color: AppColors.primary,
                      fontSize: 14, // ✅ web me small
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 14),

            // ✅ Sign In
            AppButton(
              title: "Sign In",
              onPressed: () {
                Navigator.pushNamed(context, AppRoutes.mainNav);
              },
            ),

            const SizedBox(height: 8),

            // ✅ Create account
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
                    fontSize: 14, // ✅ web me small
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
              // ✅ WEB: No scroll (fixed height), Mobile: scroll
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
