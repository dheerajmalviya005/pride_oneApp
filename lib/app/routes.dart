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
import '../menu/side_menu_all_screen/corporate_actions_screen.dart';
import '../menu/side_menu_all_screen/ipo_analytics_screen.dart';
import '../menu/side_menu_all_screen/calendar_screen.dart';
import '../screens/markets/market_events_subscreens/indices_list_page.dart';
import '../screens/markets/market_events_subscreens/top_gainers_losers_screen.dart';
import '../menu/side_menu_all_screen/PanCardKYCScreen/PanCardKYC1.dart';
import '../menu/side_menu_all_screen/PanCardKYCScreen/PanCardKYC2.dart';
import '../menu/side_menu_all_screen/PlanScreens/PlanGridScreen.dart';
import '../screens/search_com[ponent/search_stocks_screen1.dart';
import '../screens/markets/market_events_subscreens/live_pulse_screen.dart';
import '../screens/markets/market_events_subscreens/snap_trade/snap_trade_screen.dart';
import '../menu/side_menu_all_screen/chat_screen.dart';
import '../menu/side_menu_all_screen/career_screen.dart';
import '../menu/side_menu_all_screen/complaint_board_screen.dart';
import '../menu/side_menu_all_screen/disclaimer.dart';
import '../menu/side_menu_all_screen/disclosure.dart';
import '../menu/side_menu_all_screen/refund_policy.dart';
import '../menu/side_menu_all_screen/PlanScreens/PremiumPlanSheetModel/payment_status_screen.dart';
import '../screens/profile/sub_profile_screens/EditProfileScreen.dart';
import '../menu/side_menu_all_screen/PrivacyPolicy.dart';
import '../screens/markets/market_events_subscreens/stock_financial_detail_screen.dart';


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
  static const panCardKYC1 = "/panCardKYC1";
  static const panCardKYC2 = "/panCardKYC2";
  static const planGridScreen = "/planGridScreen";
  static const searchstock = "/searchstock";
  static const livepulse = "/livepulse";
  static const snaptrade = "/snaptrade";
  static const chat = "/chat";
  static const career = "/career";
  static const complaint = "/complaint";
  static const disclaimer = "/disclaimer";
  static const disclosure = "/disclosure";
  static const refundpolicy = "/refundpolicy";
  static const paymentStatus = "/paymentStatus";
  static const editProfile = "/editProfile";
    static const stockdetail = "/stockdetail";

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
      final args =
          ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

      return MainNav(initialIndex: args?["initialIndex"] ?? 0);
    },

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
    panCardKYC1: (_) => const PanCardKyc1Screen(),
    panCardKYC2: (_) => const PanCardKyc2Screen(),
    planGridScreen: (_) => const PlanGridScreen(),
    searchstock: (_) => const SearchScreen2(),
    livepulse: (_) => const LivePulseScreen(),
    snaptrade: (context) {
  final args = ModalRoute.of(context)!.settings.arguments as Map;

  return SnapTradeScreen(
    symbol: args['symbol'],
    name: args['name'],
    imageUrl: args['imageUrl'] ?? '',
  );
},
    chat: (_) => const ChatScreen(),
    career: (_) => const CareerScreen(),
    complaint: (_) => const ComplaintBoardScreen(),
    disclaimer: (_) => const DisclaimerScreen(),
    disclosure: (_) => const DisclosureScreen(),
    refundpolicy: (_) => const RefundPolicyScreen(),
    privacyPolicyScreen: (_) => const PrivacyPolicyScreen(),
    stockdetail: (context) {
  final args =
      ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>?;

  return StockFinancialDetailScreen(
    symbol: (args?['symbol'] ?? '').toString(),
    name: (args?['name'] ?? '').toString(),
    imageUrl: (args?['imageUrl'] ?? '').toString(),
  );
},
    paymentStatus: (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

      return PaymentStatusScreen(
        status: args["status"] as PaymentResultStatus,
        title: args["title"] as String,
        message: args["message"] as String,
        orderId: args["orderId"] as String?,
      );
    },

    editProfile: (context) {
      final args =
          ModalRoute.of(context)!.settings.arguments as Map<String, dynamic>;

      return EditProfileScreen(profile: args["profile"] as UserProfileModel);
    },
  };
}
