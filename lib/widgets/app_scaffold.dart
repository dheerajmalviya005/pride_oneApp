import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import '../menu/side_menu.dart';
import '../widgets/screen_header.dart';

import '../menu/global_menu.dart';
import '../menu/routes.dart';

class AppScaffold extends StatefulWidget {
  final String title;
  final String menuKey;
  final Widget child;

  /// ✅ NEW: Profile jaisi screens pe hamburger hide karna ho to false pass karo
  final bool showHamburger;

  const AppScaffold({
    super.key,
    required this.title,
    required this.menuKey,
    required this.child,
    this.showHamburger = true, // ✅ default ON
  });

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  final menuCtrl = appMenuCtrl;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      menuCtrl.setActive(widget.menuKey);
    });

    menuCtrl.onSelect = (item) async {
      final route = ROUTES[item.key];

      if (route == null || route.isEmpty) {
        debugPrint("❌ No route mapped for key=${item.key}");
        return;
      }

      menuCtrl.setActive(item.key);

      menuCtrl.close();
      await Future.delayed(const Duration(milliseconds: 160));
      if (!mounted) return;

      Navigator.of(context).pushReplacementNamed(route);
    };
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: AppColors.pageGradient(context),
            ),
          ),
        ),
        Scaffold(
          extendBody: true,
          backgroundColor: Colors.transparent,
          body: SafeArea(
            top: false,
            child: Column(
              children: [
                // ✅ pass flag to header
                ScreenHeader(
                  title: widget.title,
                  menuKey: widget.menuKey,
                  menuCtrl: menuCtrl,
                  showHamburger: widget.showHamburger,
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ),

        // ✅ SideMenu will still exist, but if showHamburger=false
        // user can't open it from hamburger (exactly what you want for Profile)
        Positioned.fill(
          child: Material(
            type: MaterialType.transparency,
            child: SideMenu(controller: menuCtrl),
          ),
        ),
      ],
    );
  }
}
