import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import '../core/constants/app_icons.dart';
import '../menu/menu_controller.dart';
import '../core/constants/assets.dart';

class ScreenHeader extends StatelessWidget {
  final String title;
  final String? menuKey;
  final SideMenuController? menuCtrl;

  /// ✅ NEW: hamburger show/hide
  final bool showHamburger;

  const ScreenHeader({
    super.key,
    this.title = "",
    this.menuKey,
    this.menuCtrl,
    this.showHamburger = true, // ✅ default ON
  });

  @override
  Widget build(BuildContext context) {
    if (menuCtrl != null &&
        menuKey != null &&
        menuKey!.isNotEmpty &&
        menuCtrl!.activeKey != menuKey) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        menuCtrl!.setActive(menuKey!);
      });
    }

    return Material(
      type: MaterialType.transparency,
      child: Padding(
        padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.transparent,
            border: Border(
              bottom: BorderSide(
                color: AppColors.isDark(context)
                    ? const Color(0xFF2A2A2A)
                    : const Color(0xFFF0F0F0),
                width: 1,
              ),
            ),
          ),
          child: SizedBox(
            height: 48,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: (!showHamburger || menuCtrl == null)
                      ? const SizedBox(
                          width: 40,
                          height: 40,
                        ) // ✅ keeps title centered
                      : InkWell(
                          onTap: () => menuCtrl!.open(),
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Image.asset(
                                AppAssets.sidemenu,
                                width: 36,
                                height: 36,
                                fit: BoxFit.contain,
                              ),
                            ),
                          ),
                        ),
                ),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.text(context),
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
