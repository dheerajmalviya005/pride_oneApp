import 'package:flutter/material.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../app/routes.dart';
import '../../services/auth_storage.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    checkLogin();
  }

  Future<void> checkLogin() async {
    await Future.delayed(const Duration(seconds: 2));

    final token = await AuthStorage.getAccessToken();

    if (!mounted) return;

    if (token != null && token.isNotEmpty) {
      Navigator.pushReplacementNamed(context, AppRoutes.mainNav);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWeb = size.width > 600;

    final double contentWidth = isWeb ? 420 : size.width;

    // ✅ Theme ke hisaab se logo choose hoga
    final String splashLogo = isDark ? AppAssets.pridelogo : AppAssets.logo;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? AppColors.darkPageGradient
              : AppColors.lightPageGradient,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: contentWidth),
            child: Stack(
              children: [
                isWeb
                    ? Positioned(
                        top: 50,
                        left: 0,
                        right: 0,
                        child: Center(
                          child: Image.asset(
                            splashLogo,
                            width: 220,
                            fit: BoxFit.contain,
                          ),
                        ),
                      )
                    : Center(
                        child: Image.asset(
                          splashLogo,
                          width: size.width * 0.55,
                          fit: BoxFit.contain,
                        ),
                      ),

                Positioned(
                  bottom: isWeb ? 0 : -20,
                  left: 0,
                  right: 0,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Image.asset(
                      AppAssets.barImage,
                      width: isWeb ? 360 : size.width,
                      fit: BoxFit.contain,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
