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
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.splash,
      builder: (context, child) {
        return SafeArea(
          top: false,
          left: false,
          right: false,
          bottom: true,
          child: child ?? const SizedBox(),
        );
      },
    );
  }
}
