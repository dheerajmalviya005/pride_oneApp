import 'package:flutter/material.dart';

import '../../widgets/curved_bottom_nav.dart';
import '../home_main_component/home_screen.dart';
import '../../core/constants/colors.dart';
import '../markets/markets_home.dart';
import '../search_com[ponent/search_stocks_screen.dart';
import '../Watchlist/WatchlistScreen.dart';
import '../profile/profile_screen.dart';

class MainNav extends StatefulWidget {
  final int initialIndex;

  const MainNav({super.key, this.initialIndex = 0});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  late int _index;

  final _pages = const [
    RecommendationsScreen(),
    MarketsHome(),
    SearchStocksScreen(),
    WatchlistScreen(),
    ProfileScreen(),
  ];

  @override
  void initState() {
    super.initState();
    _index = widget.initialIndex;
  }

  void _onTap(int i) {
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context),
      body: _pages[_index],
      bottomNavigationBar: CurvedBottomNav(currentIndex: _index, onTap: _onTap),
    );
  }
}
