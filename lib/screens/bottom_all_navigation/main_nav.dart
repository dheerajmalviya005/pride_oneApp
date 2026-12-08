import 'package:flutter/material.dart';

import '../../widgets/curved_bottom_nav.dart';
import '../../menu/side_menu.dart';
import '../../menu/global_menu.dart';
import '../../menu/menu_aware_bottom_nav.dart';
import '../home_main_component/home_screen.dart';
import '../../core/constants/colors.dart';
import '../profile/profile_screen.dart';
import '../../menu/side_menu_all_screen/PlanScreens/PlanGridScreen.dart';
import '../newHub/NewsDetailScreen.dart';

class MainNav extends StatefulWidget {
  final int initialIndex;

  const MainNav({super.key, this.initialIndex = 0});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  late int _index;

  final _pages = const [
    RecommendationsScreen(), // index 0 = Home
    NewsDetailScreen(), // index 1 = News
    PlanGridScreen(), // index 2 = Service
    ProfileScreen(), // index 3 = Profile
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex.clamp(0, _pages.length - 1);
  }

  void _onTap(int i) {
    setState(() => _index = i);

    if (i == 0) {
      appMenuCtrl.setActive("home");
    }
  }

  void _goToHome() {
    setState(() => _index = 0);
    appMenuCtrl.setActive("home");
    appMenuCtrl.close();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        if (_index != 0) {
          _goToHome();
        }
      },
      child: Stack(
        children: [
          Scaffold(
            extendBody: true,
            backgroundColor: AppColors.bg(context),
            body: _pages[_index],
            bottomNavigationBar: MenuAwareBottomNav(
              child: CurvedBottomNav(
                currentIndex: _index,
                onTap: _onTap,
              ),
            ),
          ),
          Positioned.fill(
            child: Material(
              type: MaterialType.transparency,
              child: SideMenu(controller: appMenuCtrl),
            ),
          ),
        ],
      ),
    );
  }
}
