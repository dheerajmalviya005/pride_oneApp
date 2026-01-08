import 'package:flutter/material.dart';
import '../../widgets/curved_bottom_nav.dart';
import '../home_main_component/home_screen.dart';
import '../../core/constants/colors.dart';
import '../markets/markets_home.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});
  @override
  Widget build(_) => const Center(child: Text("Search"));
}

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});
  @override
  Widget build(_) => const Center(child: Text("Watchlist"));
}

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});
  @override
  Widget build(_) => const Center(child: Text("Profile"));
}

class MainNav extends StatefulWidget {
  const MainNav({super.key});

  @override
  State<MainNav> createState() => _MainNavState();
}

class _MainNavState extends State<MainNav> {
  int _index = 0;

  final _pages = const [
    RecommendationsScreen(),
    MarketsHome(),
    SearchScreen(),
    WatchlistScreen(),
    ProfileScreen(),
  ];

  void _onTap(int i) {
    setState(() => _index = i);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg(context), // ✅ important (gap fill)
      body: _pages[_index],
      bottomNavigationBar: CurvedBottomNav(currentIndex: _index, onTap: _onTap),
    );
  }
}
