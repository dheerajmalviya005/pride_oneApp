import 'package:flutter/material.dart';
import '../services/profile_service.dart';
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
import '../menu/side_menu_all_screen/PanCardKYCScreen/PanCardKYC1.dart';
import '../menu/side_menu_all_screen/PanCardKYCScreen/PanCardKYC2.dart';
import '../menu/side_menu_all_screen/PlanScreens/PlanGridScreen.dart';
import '../menu/side_menu_all_screen/complaint_board_screen.dart';
import '../menu/side_menu_all_screen/disclaimer.dart';
import '../menu/side_menu_all_screen/disclosure.dart';
import '../menu/side_menu_all_screen/PlanScreens/PremiumPlanSheetModel/payment_status_screen.dart';
import '../screens/profile/sub_profile_screens/EditProfileScreen.dart';
import '../menu/side_menu_all_screen/PrivacyPolicy.dart';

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
  static const panCardKYC1 = "/panCardKYC1";
  static const panCardKYC2 = "/panCardKYC2";
  static const planGridScreen = "/planGridScreen";
  static const complaint = "/complaint";
  static const disclaimer = "/disclaimer";
  static const disclosure = "/disclosure";
  static const paymentStatus = "/paymentStatus";
  static const editProfile = "/editProfile";

  static const String privacyPolicyScreen = '/privacy-policy';

  static Map<String, WidgetBuilder> get routes => {
        splash: (_) => const SplashScreen(),
        login: (_) => const LoginScreen(),
        welcome: (_) => const WelcomeScreen(),
        register: (_) => const RegisterScreen(),
        forgot: (_) => const ForgotPasswordScreen(),
        passwordsent: (_) => const PasswordResetSentScreen(),
        otpverify: (_) => const OtpVerifyScreen(),
        resetpassword: (_) => const ResetPasswordScreen(),
        mainNav: (context) {
          final args = ModalRoute.of(context)?.settings.arguments
              as Map<String, dynamic>?;

          return MainNav(initialIndex: args?["initialIndex"] ?? 0);
        },
        contact: (_) => const ContactCardScreen(),
        about: (_) => const AbouteUsScreen(),
        terms: (_) => const TermsConditionsScreen(),
        calculator: (_) => const CalculatorsHubScreen(),
        investorCharter: (_) => const InvestorCharterScreen(),
        grievanceredressal: (_) => const GrievanceRedressalScreen(),
        panCardKYC1: (_) => const PanCardKyc1Screen(),
        panCardKYC2: (_) => const PanCardKyc2Screen(),
        planGridScreen: (_) => const PlanGridScreen(),
        complaint: (_) => const ComplaintBoardScreen(),
        disclaimer: (_) => const DisclaimerScreen(),
        disclosure: (_) => const DisclosureScreen(),
        privacyPolicyScreen: (_) => const PrivacyPolicyScreen(),
        paymentStatus: (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;

          return PaymentStatusScreen(
            status: args["status"] as PaymentResultStatus,
            title: args["title"] as String,
            message: args["message"] as String,
            orderId: args["orderId"] as String?,
          );
        },
        editProfile: (context) {
          final args = ModalRoute.of(context)!.settings.arguments
              as Map<String, dynamic>;

          return EditProfileScreen(profile: args["profile"] as UserProfileModel);
        },
      };
}
