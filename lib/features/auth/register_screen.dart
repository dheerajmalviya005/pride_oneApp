import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../widgets/app_textfield.dart';
import '../../app/routes.dart';
import '../../services/auth_service.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _pass = TextEditingController();
  final _confirm = TextEditingController();

  bool _isLoading = false;
  final AuthService _authService = AuthService();

  bool _agree = false;

  final List<_ServiceItem> _items = const [
    _ServiceItem(
      label: "Equity Cash",
      value: "equity",
      icon: AppIcons.featherTrendingUp,
    ),
    _ServiceItem(
      label: "Stock Future",
      value: "stock_future",
      icon: AppIcons.featherBarChart2,
    ),
    _ServiceItem(
      label: "Index Future",
      value: "index_future",
      icon: AppIcons.featherActivity,
    ),
    _ServiceItem(
      label: "Index Option",
      value: "index_option",
      icon: AppIcons.featherPieChart,
    ),
    _ServiceItem(
      label: "Index Option 2",
      value: "index_option_2",
      icon: AppIcons.featherLayers,
    ),
  ];

  final Set<String> _services = <String>{};

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _pass.dispose();
    _confirm.dispose();
    super.dispose();
  }

  bool get _isWebLayout {
    final w = MediaQuery.of(context).size.width;
    return kIsWeb || w >= 900;
  }

  void _toggleService(String v) {
    setState(() {
      if (_services.contains(v)) {
        _services.remove(v);
      } else {
        _services.add(v);
      }
    });
  }

  Future<void> _openServiceSheet() async {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return Container(
          height: MediaQuery.of(context).size.height * 0.55,
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : AppColors.white,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // header
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 14, 10, 10),
                child: Row(
                  children: [
                    const Expanded(
                      child: Text(
                        "Select Services",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
              ),
              Divider(
                // color: isDark ? Colors.white12 : AppColors.border,
                height: 1,
              ),

              Expanded(
                child: ListView.builder(
                  itemCount: _items.length,
                  itemBuilder: (context, i) {
                    final item = _items[i];
                    final selected = _services.contains(item.value);

                    return InkWell(
                      onTap: () => _toggleService(item.value),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? (isDark
                                    ? Colors.white10
                                    : const Color(0xFFFFF5F5))
                              : Colors.transparent,
                          border: Border(
                            bottom: BorderSide(
                              color: isDark
                                  ? Colors.white10
                                  : const Color(0xFFE5E7EB),
                              width: 0.5,
                            ),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected
                                  ? AppIcons.featherCheckSquare
                                  : AppIcons.featherSquare,
                              size: 20,
                              color: selected
                                  ? AppColors.primary
                                  : (isDark
                                        ? Colors.white70
                                        : const Color(0xFF57534E)),
                            ),
                            const SizedBox(width: 10),
                            Icon(
                              item.icon,
                              size: 20,
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF333333),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                item.label,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.white
                                      : const Color(0xFF000000),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              Padding(
                padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                child: AppButton(
                  title: "Done",
                  onPressed: () => Navigator.pop(context),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _createAccount() async {
    final name = _name.text.trim();
    final email = _email.text.trim();
    final phone = _phone.text.trim();
    final pass = _pass.text.trim();
    final confirm = _confirm.text.trim();

    if (name.isEmpty ||
        email.isEmpty ||
        phone.isEmpty ||
        pass.isEmpty ||
        confirm.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Please fill all fields")));
      return;
    }

    if (pass != confirm) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Passwords do not match")));
      return;
    }

    if (_services.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select at least one service")),
      );
      return;
    }

    if (!_agree) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please agree to Terms and Conditions")),
      );
      return;
    }

    try {
      setState(() => _isLoading = true);

      final response = await _authService.register(
        email: email,
        mobile: phone,
        password: pass,
        fullName: name,
        segment: _services.toList(),
      );

      print("REGISTER SUCCESS: $response");

      if (!mounted) return;

      Navigator.pushNamed(context, AppRoutes.otpverify, arguments: phone);
    } catch (e) {
      print("REGISTER ERROR: $e");

      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    final isWeb = _isWebLayout;
    final maxWidth = isWeb ? 560.0 : 420.0;

    final pad = EdgeInsets.symmetric(
      horizontal: isWeb ? 28 : 20,
      vertical: isWeb ? 18 : 20,
    );

    final logoW = isWeb
        ? (size.height * 0.30).clamp(220.0, 320.0)
        : (size.width * 0.52).clamp(170.0, 240.0);

    final gapTop = isWeb ? 8.0 : 34.0;

    Widget logo() {
      final isDark = Theme.of(context).brightness == Brightness.dark;
      final String registerImage = isDark
          ? AppAssets.sign
          : AppAssets.frameRegister;

      return SizedBox(
        width: logoW,
        height: logoW,
        child: ClipRect(
          child: Align(
            alignment: Alignment.center,
            widthFactor: 0.72,
            heightFactor: 0.72,
            child: Image.asset(registerImage, fit: BoxFit.contain),
          ),
        ),
      );
    }

    Widget dropdownTrigger() {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Select Trading Services",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              // color: isDark ? Colors.white : AppColors.text,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _openServiceSheet,
            borderRadius: BorderRadius.circular(25),
            child: Container(
              height: 46,
              padding: const EdgeInsets.symmetric(horizontal: 15),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : AppColors.white,
                borderRadius: BorderRadius.circular(25),
                border: Border.all(
                  color: isDark ? Colors.white12 : const Color(0xFFE5E7EB),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      _services.isNotEmpty
                          ? "${_services.length} Selected"
                          : "Select Services...",
                      style: TextStyle(
                        fontSize: 14,
                        color: isDark
                            ? Colors.white70
                            : const Color(0xFF333333),
                      ),
                    ),
                  ),
                  Icon(
                    AppIcons.featherChevronDown,
                    size: 20,
                    color: isDark ? Colors.white70 : const Color(0xFF333333),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    }

    Widget termsRow() {
      final isDark = Theme.of(context).brightness == Brightness.dark;

      return InkWell(
        onTap: () => setState(() => _agree = !_agree),
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Icon(
                _agree ? AppIcons.featherCheckSquare : AppIcons.featherSquare,
                size: 20,
                color: _agree
                    ? AppColors.primary
                    : (isDark
                          ? AppColors.darkMuted2
                          : const Color.fromARGB(255, 220, 225, 233)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: TextStyle(
                      fontSize: 14,
                      color: isDark ? AppColors.darkText : AppColors.lightText,
                    ),
                    children: const [
                      TextSpan(text: "Agree with all the "),
                      TextSpan(
                        text: "Terms and Conditions",
                        style: TextStyle(
                          decoration: TextDecoration.underline,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    Widget alreadyAccount() {
      return InkWell(
        onTap: () => Navigator.pushNamed(context, AppRoutes.login),
        child: Container(
          margin: const EdgeInsets.only(top: 10),
          padding: const EdgeInsets.only(bottom: 2),
          decoration: const BoxDecoration(
            border: Border(
              bottom: BorderSide(color: AppColors.primary, width: 1),
            ),
          ),
          child: const Text(
            "I already have an account",
            style: TextStyle(
              color: AppColors.primary,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      );
    }

    Widget form() {
      return ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(height: gapTop),
            Center(child: logo()),
            const SizedBox(height: 16),

            AppTextField(
              label: "Name",
              hintText: "Enter your name...",
              icon: AppIcons.featherUser,
              controller: _name,
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Email Address",
              hintText: "Enter your email address...",
              icon: AppIcons.featherMail,
              controller: _email,
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Phone Number",
              hintText: "Enter your phone number...",
              icon: AppIcons.featherPhone,
              controller: _phone,
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 12),

            AppTextField(
              label: "Password",
              hintText: "Enter your password...",
              icon: AppIcons.featherLock,
              controller: _pass,
              isPassword: true,
            ),

            const SizedBox(height: 12),

            // Confirm Password
            AppTextField(
              label: "Confirm Password",
              hintText: "Confirm your password...",
              icon: AppIcons.featherLock,
              controller: _confirm,
              isPassword: true, // ✅ bas itna
            ),

            const SizedBox(height: 10),

            dropdownTrigger(),

            const SizedBox(height: 14),

            termsRow(),

            const SizedBox(height: 10),

            AppButton(
              title: _isLoading ? "Please wait..." : "Create Account",
              onPressed: _isLoading ? null : _createAccount,
            ),

            const SizedBox(height: 10),

            Center(child: alreadyAccount()),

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
            padding: pad,
            child: Center(
              // ✅ Web: no scroll (unless really small height)
              child: isWeb
                  ? LayoutBuilder(
                      builder: (context, constraints) {
                        final needScroll =
                            constraints.maxHeight < 760; // ✅ threshold
                        final child = needScroll
                            ? SingleChildScrollView(child: form())
                            : form();

                        return ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: child,
                        );
                      },
                    )
                  : LayoutBuilder(
                      builder: (context, constraints) {
                        return SingleChildScrollView(
                          keyboardDismissBehavior:
                              ScrollViewKeyboardDismissBehavior.onDrag,
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              minHeight: constraints.maxHeight,
                            ),
                            child: Center(child: form()),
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

class _ServiceItem {
  final String label;
  final String value;
  final IconData icon;
  const _ServiceItem({
    required this.label,
    required this.value,
    required this.icon,
  });
}
