import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../menu/menu_config.dart';
import '../../menu/routes.dart';
import '../../widgets/screen_header.dart';

import '../../services/research_report_service.dart';
import './recommendations/reports_list.dart';
import './recommendations/research_list.dart';
import '../../menu/global_menu.dart';

class RecommendationsScreen extends StatefulWidget {
  const RecommendationsScreen({super.key});

  @override
  State<RecommendationsScreen> createState() => _RecommendationsScreenState();
}

class _RecommendationsScreenState extends State<RecommendationsScreen> {
  final ResearchReportService _reportService = ResearchReportService();

  String selectedTab = "research";

  bool _isLoadingReports = false;
  bool _isRefreshingReports = false;
  String? _reportsError;
  List<ReportItem> reports = [];

  bool _isLoadingResearch = false;
  bool _isRefreshingResearch = false;
  String? _researchError;
  List<ResearchItem> recommendations = [];

  @override
  void initState() {
    super.initState();

    appMenuCtrl.onSelect = (MenuItemModel item) {
      final route = ROUTES[item.key];
      if (route == null) return;

      appMenuCtrl.close();
      Navigator.pushNamed(context, route);
    };

    appMenuCtrl.onLogout = () => debugPrint("Logout");
    appMenuCtrl.onDelete = () => debugPrint("Delete Account confirmed");

    _fetchResearch();
    _fetchReports();
  }

  Future<void> _fetchReports({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _isRefreshingReports = true;
        _reportsError = null;
      });
    } else {
      setState(() {
        _isLoadingReports = true;
        _reportsError = null;
      });
    }

    try {
      final result = await _reportService.fetchReports(page: 1, pageSize: 20);

      if (!mounted) return;
      setState(() {
        reports = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _reportsError = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoadingReports = false;
        _isRefreshingReports = false;
      });
    }
  }

  Future<void> _fetchResearch({bool isRefresh = false}) async {
    if (isRefresh) {
      setState(() {
        _isRefreshingResearch = true;
        _researchError = null;
      });
    } else {
      setState(() {
        _isLoadingResearch = true;
        _researchError = null;
      });
    }

    try {
      final result = await _reportService.fetchResearch(page: 1, pageSize: 20);

      if (!mounted) return;
      setState(() {
        recommendations = result;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _researchError = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (!mounted) return;
      setState(() {
        _isLoadingResearch = false;
        _isRefreshingResearch = false;
      });
    }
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
                  menuKey: "home",
                  menuCtrl: appMenuCtrl,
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
                              ? ResearchList(
                                  data: recommendations,
                                  isLoading: _isLoadingResearch,
                                  isRefreshing: _isRefreshingResearch,
                                  error: _researchError,
                                  onRefresh: () =>
                                      _fetchResearch(isRefresh: true),
                                )
                              : ReportsList(
                                  data: reports,
                                  isLoading: _isLoadingReports,
                                  isRefreshing: _isRefreshingReports,
                                  error: _reportsError,
                                  onRefresh: () =>
                                      _fetchReports(isRefresh: true),
                                ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
