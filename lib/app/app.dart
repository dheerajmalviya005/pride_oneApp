import 'package:flutter/material.dart';
import 'theme.dart';
import 'routes.dart';

class PrideOneApp extends StatelessWidget {
  const PrideOneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "PrideOne",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routes: AppRoutes.routes,
      initialRoute: AppRoutes.splash,
    );
  }
}
