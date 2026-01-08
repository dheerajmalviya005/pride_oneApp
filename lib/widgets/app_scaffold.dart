import 'package:flutter/material.dart';
import '../core/constants/colors.dart';
import '../menu/menu_controller.dart';
import '../menu/side_menu.dart';
import '../widgets/screen_header.dart';

class AppScaffold extends StatefulWidget {
  final String title;
  final String menuKey;
  final Widget child;

  const AppScaffold({
    super.key,
    required this.title,
    required this.menuKey,
    required this.child,
  });

  @override
  State<AppScaffold> createState() => _AppScaffoldState();
}

class _AppScaffoldState extends State<AppScaffold> {
  final SideMenuController menuCtrl = SideMenuController();

  @override
  void dispose() {
    menuCtrl.dispose();
    super.dispose();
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
                ScreenHeader(
                  title: widget.title,
                  menuKey: widget.menuKey,
                  menuCtrl: menuCtrl,
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ),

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
