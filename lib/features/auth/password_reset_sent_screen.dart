import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_button.dart';

class PasswordResetSentScreen extends StatelessWidget {
  const PasswordResetSentScreen({super.key});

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
        ? (size.height * 0.30).clamp(240.0, 340.0)
        : (size.width * 0.62).clamp(200.0, 280.0);

    final bgColor = AppColors.surface(context);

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
                child: Image.asset(
                  AppAssets.resetIllustration,
                  fit: BoxFit.contain,
                ),
              ),
            ),

            const SizedBox(height: 18),

            Text(
              "Password Reset Sent.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontSize: 24,
                fontWeight: FontWeight.w700,
                color: AppColors.text(context),
              ),
            ),

            const SizedBox(height: 8),

            Text(
              "Please check your email in a few minutes -\nwe’ve sent you an email containing password recovery link.",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 16,
                fontWeight: FontWeight.w400,
                height: 20 / 16,
                color: AppColors.textMuted(context),
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              child: AppButton(
                title: "Continue",
                onPressed: () {
                  // Navigator.pushNamed(context, AppRoutes.resetPasswordLoading);
                },
              ),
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
                  fontWeight: FontWeight.w700,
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
