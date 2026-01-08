// lib/screens/recommendations/recommendations_screen.dart
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../menu/menu_controller.dart';
import '../../menu/menu_config.dart';
import '../../menu/routes.dart';
import '../../widgets/screen_header.dart';
import '../../menu/side_menu.dart';

import './recommendations/reports_list.dart';
import './recommendations/research_list.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final SideMenuController menuCtrl = SideMenuController();

  String selectedTab = "research";

  // ✅ dummy data (aap API se fill karoge)
  final List<ResearchItem> recommendations = const [
    ResearchItem(
      id: "1",
      title: "Pride Trading",
      date: "5 September 2025 - 3:23 PM",
      cash: "CASH",
      buyPrice: "227.0",
      targetPrice: "250.0",
      stopLoss: "220.0",
      description: "Close All Intraday Positions",
      subDescription:
          "Kindly close all remaining positions before market Closes",
      website: "Pudecons.com",
    ),
    ResearchItem(
      id: "2",
      title: "Pride Trading",
      date: "5 September 2025 - 3:23 PM",
      cash: "CASH",
      buyPrice: "227.0",
      targetPrice: "250.0",
      stopLoss: "220.0",
      description: "Close All Intraday Positions",
      subDescription:
          "Kindly close all remaining positions before market Closes",
      website: "Pudecons.com",
    ),
    ResearchItem(
      id: "3",
      title: "Pride Trading",
      date: "5 September 2025 - 3:23 PM",
      cash: "CASH",
      buyPrice: "227.0",
      targetPrice: "250.0",
      stopLoss: "220.0",
      description: "Close All Intraday Positions",
      subDescription:
          "Kindly close all remaining positions before market Closes",
      website: "Pudecons.com",
    ),
  ];

  final List<ReportItem> reports = const [
    ReportItem(
      id: "1",
      name: "EMAMI",
      cmp: "572",
      description:
          "Lorem ipsum dolor sit amet consectetur adipiscing elit fermentum a porta, odio tristiq erat congue cursus turpis vitae dictumst lobortis.",
      details: ReportDetails(
        buy: "98.78",
        target1: "98.78",
        target2: "98.78",
        stopLoss: "98.78",
      ),
    ),
    ReportItem(
      id: "2",
      name: "ZOMATO",
      cmp: "572",
      description: "Lorem ipsum dolor sit amet consectetur adipiscing elit",
    ),
    ReportItem(
      id: "3",
      name: "WIPRO",
      cmp: "572",
      description: "Lorem ipsum dolor sit amet consectetur adipiscing elit",
    ),
    ReportItem(
      id: "4",
      name: "TCS",
      cmp: "572",
      description: "Lorem ipsum dolor sit amet consectetur adipiscing elit",
    ),
    ReportItem(
      id: "5",
      name: "TCS",
      cmp: "572",
      description: "Lorem ipsum dolor sit amet consectetur adipiscing elit",
    ),
  ];

  @override
  void initState() {
    super.initState();

    // ✅ side menu click navigation (central mapping via ROUTES)
    menuCtrl.onSelect = (MenuItemModel item) {
      final route = ROUTES[item.key];

      // delete/null case
      if (route == null) return;

      // close menu
      menuCtrl.close();

      // navigate
      Navigator.pushNamed(context, route);
    };

    menuCtrl.onLogout = () => debugPrint("Logout");
    menuCtrl.onDelete = () => debugPrint("Delete Account confirmed");
  }

  @override
  void dispose() {
    menuCtrl.dispose();
    super.dispose();
  }

  Widget _tabs(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final bool isWebLayout = kIsWeb || w >= 900;

    final bg = const Color(0xFFFFF4D9);
    final activeBg = const Color(0xFFFFB718);

    final tabTextInactive = const Color(0xFF888888);
    final tabTextActive = AppColors.white;

    return Align(
      alignment: Alignment.center,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: isWebLayout ? 560 : w),
        child: Container(
          width: double.infinity,
          margin: const EdgeInsets.symmetric(vertical: 5),
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(25),
          ),
          child: Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => selectedTab = "research"),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selectedTab == "research"
                          ? activeBg
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.featherFileText,
                          size: 18,
                          color: selectedTab == "research"
                              ? tabTextActive
                              : tabTextInactive,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Research",
                          style: TextStyle(
                            fontSize: 16.66,
                            fontWeight: FontWeight.w600,
                            color: selectedTab == "research"
                                ? tabTextActive
                                : tabTextInactive,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => setState(() => selectedTab = "reports"),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: selectedTab == "reports"
                          ? activeBg
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          AppIcons.featherBarChart2,
                          size: 18,
                          color: selectedTab == "reports"
                              ? tabTextActive
                              : tabTextInactive,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          "Reports",
                          style: TextStyle(
                            fontSize: 16.66,
                            fontWeight: FontWeight.w600,
                            color: selectedTab == "reports"
                                ? tabTextActive
                                : tabTextInactive,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final bool isWebLayout = kIsWeb || w >= 900;

    final double maxWidth = isWebLayout ? 620 : double.infinity;
    final double sidePad = isWebLayout ? 18 : 14;

    return Stack(
      children: [
        // ✅ background gradient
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
            child: Column(
              children: [
                ScreenHeader(
                  title: "Recommendations",
                  menuKey: "ipo",
                  menuCtrl: menuCtrl,
                ),

                Padding(
                  padding: EdgeInsets.symmetric(horizontal: sidePad),
                  child: _tabs(context),
                ),

                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: maxWidth),
                      child: Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: isWebLayout ? 18 : 14,
                        ),
                        child: ScrollConfiguration(
                          behavior: ScrollConfiguration.of(
                            context,
                          ).copyWith(scrollbars: false),
                          child: selectedTab == "research"
                              ? ResearchList(data: recommendations)
                              : ReportsList(data: reports),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        // ✅ SideMenu overlay
        Positioned.fill(child: SideMenu(controller: menuCtrl)),
      ],
    );
  }
}
