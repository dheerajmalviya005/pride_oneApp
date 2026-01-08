import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import '../core/constants/app_icons.dart';
import '../menu/menu_controller.dart';

class ScreenHeader extends StatelessWidget {
  final String title;
  final String? menuKey;
  final SideMenuController? menuCtrl;

  const ScreenHeader({
    super.key,
    this.title = "Home",
    this.menuKey,
    this.menuCtrl,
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
        // ✅ ONLY status bar padding, no extra gap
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
                  child: (menuCtrl == null)
                      ? const SizedBox(width: 40, height: 40)
                      : InkWell(
                          onTap: () => menuCtrl!.open(),
                          borderRadius: BorderRadius.circular(20),
                          child: SizedBox(
                            width: 40,
                            height: 40,
                            child: Center(
                              child: Icon(
                                AppIcons.entypoMenu,
                                size: 34,
                                color: AppColors.text(context),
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
