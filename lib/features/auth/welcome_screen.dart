import 'package:flutter/material.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_button.dart';
import '../../app/routes.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isWeb = size.width > 600;

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: AppColors.pageGradient(context)),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: constraints.maxHeight),
                  child: IntrinsicHeight(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 24,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              "Stock Market Made Simple With Research Investment Guidance !!",
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.titleLarge
                                  ?.copyWith(
                                    fontSize: isWeb ? 30 : 26,
                                    fontWeight: FontWeight.w700,
                                  ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            child: Text(
                              "Professional share market trading consulting services to help.",
                              textAlign: TextAlign.center,
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: AppColors.textMuted(context),
                                    fontSize: isWeb ? 18 : null,
                                  ),
                            ),
                          ),

                          const SizedBox(height: 28),

                          Expanded(
                            child: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 420,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: isWeb ? 260 : size.width * 0.6,
                                      height: isWeb ? 260 : size.width * 0.6,
                                      alignment: Alignment.center,
                                      child: Image.asset(
                                        AppAssets.frame,
                                        fit: BoxFit.contain,
                                      ),
                                    ),

                                    const SizedBox(height: 36),

                                    AppButton(
                                      title: "Get Started",
                                      icon: AppIcons.antArrowRight,
                                      iconPosition: IconPosition.right,
                                      iconSize: 26,
                                      onPressed: () {
                                        Navigator.pushNamed(
                                          context,
                                          AppRoutes.login,
                                        );
                                      },
                                    ),

                                    const SizedBox(height: 12),

                                    // TextButton.icon(
                                    //   onPressed: () {
                                    //     Navigator.pushNamed(
                                    //       context,
                                    //       AppRoutes.login,
                                    //     );
                                    //   },
                                    //   icon: Icon(
                                    //     AppIcons.entypoChevronRight,
                                    //     color: AppColors.primary,
                                    //     size: 20,
                                    //   ),
                                    //   label: Text(
                                    //     "I already have an account",
                                    //     style: TextStyle(
                                    //       color: AppColors.primary,
                                    //       fontWeight: FontWeight.w600,
                                    //     ),
                                    //   ),
                                    // ),
                                  ],
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 10),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
