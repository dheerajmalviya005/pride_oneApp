import 'dart:io'; // ✅ platform check

import 'package:flutter/material.dart';
import 'theme.dart';
import 'routes.dart';
import '../core/navigation/app_navigator.dart';

class PrideOneApp extends StatelessWidget {
  const PrideOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: AppNavigator.navigatorKey,
      title: "PrideOne",
      debugShowCheckedModeBanner: false,

      // ✅ THEMES
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,

      // ✅ ROUTES
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.splash,

      // ✅ SAFE AREA CONTROL (IMPORTANT 🔥)
      builder: (context, child) {
        return SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: Platform.isAndroid,

          child: child ?? const SizedBox(),
        );
      },
    );
  }
}

