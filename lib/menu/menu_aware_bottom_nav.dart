import 'package:flutter/material.dart';
import 'global_menu.dart';

class MenuAwareBottomNav extends StatelessWidget {
  final Widget child;

  const MenuAwareBottomNav({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: appMenuCtrl,
      builder: (context, _) {
        final isMenuOpen = appMenuCtrl.isOpen;

        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOut,
          switchOutCurve: Curves.easeIn,
          child: isMenuOpen
              ? const SizedBox.shrink()
              : SizedBox(
                  key: const ValueKey('visible_bottom_nav'),
                  child: child,
                ),
        );
      },
    );
  }
}
