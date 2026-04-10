import 'dart:io';

import 'package:flutter/material.dart';
import 'package:in_app_update/in_app_update.dart';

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
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    _startFlow();
  }

  Future<void> _startFlow() async {
    await _checkImmediateUpdateThenLogin();
  }

  Future<void> _checkImmediateUpdateThenLogin() async {
    try {
      if (Platform.isAndroid) {
        final AppUpdateInfo updateInfo = await InAppUpdate.checkForUpdate();

        debugPrint("==== IN-APP UPDATE STATUS ====");
        debugPrint("updateAvailability: ${updateInfo.updateAvailability}");
        debugPrint(
          "immediateUpdateAllowed: ${updateInfo.immediateUpdateAllowed}",
        );
        debugPrint(
          "flexibleUpdateAllowed: ${updateInfo.flexibleUpdateAllowed}",
        );
        debugPrint("availableVersionCode: ${updateInfo.availableVersionCode}");

        final bool shouldDoImmediateUpdate =
            updateInfo.updateAvailability ==
                UpdateAvailability.updateAvailable &&
            updateInfo.immediateUpdateAllowed;

        if (shouldDoImmediateUpdate) {
          try {
            debugPrint("==== STARTING IMMEDIATE UPDATE ====");
            await InAppUpdate.performImmediateUpdate();
            debugPrint("==== IMMEDIATE UPDATE FLOW FINISHED ====");
          } catch (e) {
            debugPrint("Immediate update failed: $e");

            // Immediate update fail hone par app ko block karna hai
            if (!mounted) return;
            await _showForceUpdateDialog();
            return;
          }
        }
      }
    } catch (e) {
      debugPrint("checkForUpdate error: $e");
      // Agar update check hi fail ho gaya, to normal app flow continue kar do
      // chahe to yaha bhi block kar sakte ho
    }

    await _goNext();
  }

  Future<void> _goNext() async {
    if (_navigated) return;

    await Future.delayed(const Duration(seconds: 2));

    final token = await AuthStorage.getAccessToken();

    if (!mounted) return;

    _navigated = true;

    if (token != null && token.isNotEmpty) {
      Navigator.pushReplacementNamed(context, AppRoutes.mainNav);
    } else {
      Navigator.pushReplacementNamed(context, AppRoutes.welcome);
    }
  }

  Future<void> _showForceUpdateDialog() async {
    if (!mounted) return;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return PopScope(
          canPop: false,
          child: AlertDialog(
            title: const Text('Update Required'),
            content: const Text(
              'A new version of the app is available. Please update the app to continue.',
            ),
            actions: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () async {
                    try {
                      await InAppUpdate.performImmediateUpdate();
                    } catch (e) {
                      debugPrint("Retry immediate update failed: $e");
                    }
                  },
                  child: const Text('Update Now'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWeb = size.width > 600;

    final double contentWidth = isWeb ? 420 : size.width;

    final String splashLogo = isDark ? AppAssets.slogo : AppAssets.plogo;

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: Container(
        width: double.infinity,
        height: double.infinity,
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
                Positioned.fill(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset(
                        splashLogo,
                        width: isWeb ? 110 : size.width * 0.15,
                        fit: BoxFit.contain,
                      ),
                      const SizedBox(height: 12),
                      RichText(
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: "Pride",
                              style: TextStyle(
                                fontSize: isWeb ? 42 : 34,
                                fontWeight: FontWeight.w800,
                                color: isDark ? Colors.white : Colors.black,
                              ),
                            ),
                            const TextSpan(
                              text: " ONE",
                              style: TextStyle(
                                fontSize: 34,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFF5A300),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 6),
                      Padding(
                        padding: const EdgeInsets.only(left: 100),
                        child: Text(
                          "Powered By Pride Sphere",
                          style: TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : Colors.black54,
                            letterSpacing: 0.5,
                          ),
                        ),
                      ),
                    ],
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