// lib/routes/app_routes.dart
import 'package:flutter/material.dart';

import '../features/auth/login_screen.dart';
import '../features/splash/splash_screen.dart';
import '../features/auth/welcome_screen.dart';
import '../features/auth/register_screen.dart';
import '../features/auth/forgot_password_screen.dart';
import '../features/auth/password_reset_sent_screen.dart';
import '../features/auth/otp_verify_screen.dart';
import '../features/auth/reset_password_screen.dart';
import '../screens/bottom_all_navigation/main_nav.dart';
import '../menu/side_menu_all_screen/contact_us_screen.dart';
import '../menu/side_menu_all_screen/about_us_screen.dart';
import '../menu/side_menu_all_screen/terms_conditions_screen.dart';
import '../menu/side_menu_all_screen/calculators_hub_screen.dart';
import '../menu/side_menu_all_screen/investor_charter_screen.dart';
import '../menu/side_menu_all_screen/grievance_redressal_screen.dart';
import '../menu/side_menu_all_screen/corporate_actions_screen.dart';
import '../menu/side_menu_all_screen/ipo_analytics_screen.dart';
import '../menu/side_menu_all_screen/calendar_screen.dart';
import '../screens/markets/market_events_subscreens/indices_list_page.dart';
import '../screens/markets/market_events_subscreens/top_gainers_losers_screen.dart';

class AppRoutes {
  AppRoutes._();

  static const splash = "/";
  static const login = "/login";
  static const welcome = "/welcome";
  static const register = "/register";
  static const forgot = "/forgot";
  static const passwordsent = "/passwordsent";
  static const otpverify = "/otpverify";
  static const resetpassword = "/resetpassword";
  static const mainNav = "/mainNav";

  static const contact = "/contact";
  static const about = "/about";
  static const terms = "/terms";
  static const calculator = "/calculator";
  static const investorCharter = "/investor_charter";
  static const grievanceredressal = "/grievance_redressal";
  static const corporateActions = "/corporate_actions";
  static const ipoAnalytics = "/ipo_analytics";
  static const corporateCalendar = "/corp_calendar";
  static const indicesListPage = "/indices_list_page";
  static const topGainersLosers = "/top_gainers_losers";

  static Map<String, WidgetBuilder> get routes => {
    splash: (_) => const SplashScreen(),
    login: (_) => const LoginScreen(),
    welcome: (_) => const WelcomeScreen(),
    register: (_) => const RegisterScreen(),
    forgot: (_) => const ForgotPasswordScreen(),
    passwordsent: (_) => const PasswordResetSentScreen(),
    otpverify: (_) => const OtpVerifyScreen(),
    resetpassword: (_) => const ResetPasswordScreen(),
    mainNav: (_) => const MainNav(),

    contact: (_) => const ContactCardScreen(),
    about: (_) => const AbouteUsScreen(),
    terms: (_) => const TermsConditionsScreen(),
    calculator: (_) => const CalculatorsHubScreen(),
    investorCharter: (_) => const InvestorCharterScreen(),
    grievanceredressal: (_) => const GrievanceRedressalScreen(),
    corporateActions: (_) => const CorporateActionsScreen(),
    ipoAnalytics: (_) => const IpoAnalyticsScreen(),
    corporateCalendar: (_) => const CalendarScreen(),
    indicesListPage: (_) => const IndicesListPage(),
    topGainersLosers: (_) => const TopGainersLosersScreen(),
  };
}
