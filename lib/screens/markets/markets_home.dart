import 'package:flutter/material.dart';

import 'market_events_subscreens/indices_list_page.dart';
import '../../core/constants/assets.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/loader.dart';
import '../../../services/user_service.dart';
import '../../menu/side_menu_all_screen/calendar_screen.dart';
import '../../app/routes.dart';

import '../../menu/side_menu_all_screen/calendar_component/today_events.dart';
import '../../menu/side_menu_all_screen/calendar_component/upcoming_events.dart';
import '../../menu/side_menu_all_screen/calendar_component/calendar_models.dart';
import 'market_events_subscreens/market_filter_list_page.dart';
import '../../menu/side_menu_all_screen/ipo_analytics_screen.dart';
import 'market_events_subscreens/ofs.dart';
import 'market_events_subscreens/today_preopen_movers_screen.dart';
import 'market_events_subscreens/most_traded_companies_screen.dart';
import 'market_events_subscreens/fii_dii_modal.dart';

class MarketsHome extends StatefulWidget {
  const MarketsHome({super.key});

  @override
  State<MarketsHome> createState() => _MarketsHomeState();
}

class _MarketsHomeState extends State<MarketsHome> {
  static const List<String> _topTabs = [
    "Indices",
    // "Live Pulse",
    // "Snap Trade",
    "Screeners",
    "Events",
    "IPO",
    "OFS",
  ];

  static const List<String> _eventTabs = ["Today", "Upcoming"];

  String activeTopTab = "Indices";
  String activeEventTab = "Today";

  final ScrollController _scroll = ScrollController();
  final Map<String, GlobalKey> _sectionKeys = {
    for (final t in _topTabs) t: GlobalKey(),
  };

  bool _isJumping = false;

  final List<Map<String, String>> screeners = const [
    {"id": "7", "title": "Today's\nPreopen/Movers"},
    {"id": "2", "title": "Most Active"},
    {"id": "6", "title": "52 Week\nHigh/Low"},
    {"id": "8", "title": "Most\nTraded/Companies"},
    {"id": "1", "title": "Top Gainers/\nLosers"},
    {"id": "5", "title": "FII DII "},
  ];

  final _svc = UserService();

  bool _loadingIndices = true;
  String? _indicesErr;
  List<Map<String, dynamic>> _apiIndices = const [];

  bool _loadingEvents = true;
  String _eventsErr = "";
  List<ResultCalendarItem> _eventItems = [];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_handleScroll);

    _loadTopIndices();

    _loadEvents();
  }

  @override
  void dispose() {
    _scroll.removeListener(_handleScroll);
    _scroll.dispose();
    super.dispose();
  }

  // ===================== INDICES LOAD =====================

  Future<void> _loadTopIndices() async {
    setState(() {
      _loadingIndices = true;
      _indicesErr = null;
    });

    try {
      final res = await _svc.getMarketAndSectors(indices: [0, 4]);
      final raw = (res["indices"] as List?) ?? const [];

      final mapped = raw
          .map((e) => _mapIndexToUi(Map<String, dynamic>.from(e)))
          .toList();

      setState(() {
        _apiIndices = mapped.take(2).toList();
        _loadingIndices = false;
        _indicesErr = null;
      });
    } catch (e) {
      setState(() {
        _loadingIndices = false;
        _indicesErr = e.toString();
      });
    }
  }

  String _n2(num? v) => ((v ?? 0).toDouble()).toStringAsFixed(2);

  String _fmtDate(String? isoOrDate) {
    if (isoOrDate == null || isoOrDate.trim().isEmpty) return "";

    DateTime? dt = DateTime.tryParse(isoOrDate.trim());
    dt ??= DateTime.tryParse("${isoOrDate.trim()}T00:00:00");
    if (dt == null) return isoOrDate;

    // ✅ UTC aaye to local me convert karo
    if (dt.isUtc) {
      dt = dt.toLocal();
    }

    const m = [
      "JAN",
      "FEB",
      "MAR",
      "APR",
      "MAY",
      "JUN",
      "JUL",
      "AUG",
      "SEP",
      "OCT",
      "NOV",
      "DEC",
    ];

    final day = dt.day.toString().padLeft(2, "0");
    final mon = m[dt.month - 1];
    final yr = dt.year;

    final hh = dt.hour;
    final mm = dt.minute.toString().padLeft(2, "0");
    final ap = hh >= 12 ? "PM" : "AM";
    final h12 = (hh % 12 == 0 ? 12 : hh % 12).toString().padLeft(2, "0");

    if (dt.hour == 0 && dt.minute == 0 && dt.second == 0) {
      return "$day $mon $yr";
    }

    return "$day $mon $yr $h12:$mm$ap";
  }

  double? _toDouble(dynamic v) {
    if (v == null) return null;
    if (v is num) return v.toDouble();
    return double.tryParse(v.toString());
  }

  Map<String, dynamic> _mapIndexToUi(Map<String, dynamic> x) {
    final name = (x["name"] ?? "").toString();

    final last = _toDouble(x["last"]);

    final List hist = (x["historical"] as List?) ?? [];

    double? prevClose;

    if (hist.isNotEmpty) {
      final first = hist.first;
      if (first is Map && first["last"] != null) {
        prevClose = _toDouble(first["last"]);
      }
    }

    prevClose ??= _toDouble(x["open"]);

    final changeAbs = (last != null && prevClose != null)
        ? (last - prevClose)
        : null;

    final changePct = (last != null && prevClose != null && prevClose != 0)
        ? ((last - prevClose) / prevClose) * 100
        : null;

    final up = (changeAbs ?? 0) >= 0;

    final dateStr = _fmtDate(
      (x["interval_start"] ?? x["trade_date"])?.toString(),
    );

    return {
      "name": name,
      "price": last != null ? _n2(last) : "--",
      "changeAbs": changeAbs != null
          ? "${changeAbs >= 0 ? "+" : ""}${changeAbs.toStringAsFixed(2)}"
          : "--",
      "changePct": changePct != null
          ? "${changePct >= 0 ? "+" : ""}${changePct.toStringAsFixed(2)}%"
          : "--",
      "date": dateStr,
      "up": up,
    };
  }

  // ✅ IMPORTANT: This must be a class method, not inside build()
  Widget _indicesRow({
    required Color green,
    required Color red,
    required Color greenSoft,
    required Color redSoft,
    required Color border,
    required Color text,
    required Color muted,
  }) {
    if (_loadingIndices) {
      return Row(
        children: const [
          Expanded(child: SkeletonBox(height: 140, radius: 16)),
          SizedBox(width: 10),
          Expanded(child: SkeletonBox(height: 140, radius: 16)),
        ],
      );
    }

    if (_indicesErr != null) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border, width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                "Failed to load indices",
                style: TextStyle(color: text, fontWeight: FontWeight.w800),
              ),
            ),
            TextButton(onPressed: _loadTopIndices, child: const Text("Retry")),
          ],
        ),
      );
    }

    if (_apiIndices.isEmpty) return const SizedBox.shrink();

    return Row(
      children: [
        for (int i = 0; i < _apiIndices.length; i++) ...[
          Expanded(
            child: GestureDetector(
              onTap: () {},
              child: _IndexCard(
                item: _apiIndices[i],
                isLast: i == _apiIndices.length - 1,
                green: green,
                red: red,
                greenSoft: greenSoft,
                redSoft: redSoft,
                border: border,
                text: text,
                muted: muted,
              ),
            ),
          ),
          if (i != _apiIndices.length - 1) const SizedBox(width: 10),
        ],
      ],
    );
  }

  // ===================== EVENTS LOAD (same as CalendarScreen) =====================

  Future<void> _loadEvents() async {
    try {
      setState(() {
        _loadingEvents = true;
        _eventsErr = "";
      });

      final res = await UserService().getLatestResultCalendar();

      if (res.containsKey('data')) {
        final data = res['data'];

        if (data is Map && data.containsKey('items')) {
          final items = data['items'];

          if (items is List) {
            final calendarItems = items.map((item) {
              if (item is Map) {
                return ResultCalendarItem.fromJson(
                  Map<String, dynamic>.from(item),
                );
              }
              return ResultCalendarItem();
            }).toList();

            setState(() {
              _eventItems = calendarItems;
            });
          } else {
            setState(() {
              _eventsErr = "Items is not a List: ${items.runtimeType}";
            });
          }
        } else {
          setState(() {
            _eventsErr = "No items found in data";
          });
        }
      } else {
        setState(() {
          _eventsErr = "No 'data' key in response";
        });
      }
    } catch (e) {
      setState(() {
        _eventsErr = e.toString();
      });
    } finally {
      setState(() {
        _loadingEvents = false;
      });
    }
  }

  String _getMonthAbbreviation(int month) {
    const months = [
      "Jan",
      "Feb",
      "Mar",
      "Apr",
      "May",
      "Jun",
      "Jul",
      "Aug",
      "Sep",
      "Oct",
      "Nov",
      "Dec",
    ];
    return months[month - 1];
  }

  // ✅ Today -> only 5 items
  List<ResultCalendarItem> _getTodayEventItems() {
    final today = DateTime.now();
    final todayStr = "${today.day} ${_getMonthAbbreviation(today.month)}";

    final list = _eventItems.where((item) {
      final d = item.date;
      if (d == null) return false;
      return d.contains(todayStr);
    }).toList();

    return list.take(5).toList();
  }

  // ✅ Upcoming -> only 5 items
  List<ResultCalendarItem> _getUpcomingEventItems() {
    final today = DateTime.now();

    final list = _eventItems.where((item) {
      final d = item.date;
      if (d == null) return false;

      final dayMatch = RegExp(r'(\d+)').firstMatch(d);
      if (dayMatch != null) {
        final day = int.tryParse(dayMatch.group(1) ?? '');
        if (day != null && day > today.day) return true;
      }
      return false;
    }).toList();

    return list.take(5).toList();
  }

  Widget _eventsLoader() {
    // ✅ same style as your app loader widgets (skeleton)
    return Column(
      children: List.generate(
        3,
        (i) => const Padding(
          padding: EdgeInsets.only(bottom: 12),
          child: SkeletonBox(height: 90, radius: 16),
        ),
      ),
    );
  }

  Widget _eventsErrorBox() {
    final border = AppColors.border(context);
    final text = AppColors.text(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: Text(
              "Failed to load events",
              style: TextStyle(color: text, fontWeight: FontWeight.w800),
            ),
          ),
          TextButton(onPressed: _loadEvents, child: const Text("Retry")),
        ],
      ),
    );
  }

  // ✅ Past tab removed, PastEvents removed
  Widget _eventContent() {
    if (_loadingEvents) return _eventsLoader();
    if (_eventsErr.isNotEmpty) return _eventsErrorBox();

    if (activeEventTab == "Today") {
      return TodayEvents(items: _getTodayEventItems());
    }
    // default Upcoming
    return UpcomingEvents(items: _getUpcomingEventItems());
  }

  // ===================== EXISTING =====================

  void _jumpTo(String key) {
    final ctx = _sectionKeys[key]?.currentContext;
    if (ctx == null) return;

    _isJumping = true;
    setState(() => activeTopTab = key);

    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    ).whenComplete(() {
      Future.delayed(const Duration(milliseconds: 160), () {
        _isJumping = false;
      });
    });
  }

  void _handleScroll() {
    if (_isJumping) return;

    String current = _topTabs.first;
    double best = double.infinity;

    for (final t in _topTabs) {
      final ctx = _sectionKeys[t]?.currentContext;
      if (ctx == null) continue;

      final box = ctx.findRenderObject();
      if (box is! RenderBox) continue;

      final pos = box.localToGlobal(Offset.zero);
      final dy = pos.dy.abs();

      if (dy < best) {
        best = dy;
        current = t;
      }
    }

    if (current != activeTopTab) {
      setState(() => activeTopTab = current);
    }
  }

  @override
  Widget build(BuildContext context) {
    // ✅ Use AppColors (theme aware)
    final brand = AppColors.primary;
    final brandAlt = AppColors.primaryAlt;

    final card = AppColors.card(context);
    final border = AppColors.border(context);

    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    final green = AppColors.success(context);
    final red = AppColors.danger(context);

    final greenSoft = AppColors.isDark(context)
        ? const Color(0xFF0F2A18)
        : AppColors.lightSuccessSoft;

    final redSoft = AppColors.isDark(context)
        ? const Color(0xFF2A0F0F)
        : AppColors.lightDangerSoft;

    final warmSurface = AppColors.isDark(context)
        ? AppColors.darkSurface
        : AppColors.lightSurfaceWarm;

    return AppScaffold(
      title: "Market",
      menuKey: "market",
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            // -------- TOP TABS ROW ----------
            Container(
              decoration: BoxDecoration(
                color: card,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: border, width: 1),
              ),
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  Expanded(
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      padding: EdgeInsets.zero,
                      child: Row(
                        children: _topTabs.map((t) {
                          final active = t == activeTopTab;
                          return GestureDetector(
                            onTap: () => _jumpTo(t),
                            child: Container(
                              margin: const EdgeInsets.only(left: 6),
                              padding: const EdgeInsets.symmetric(
                                vertical: 6,
                                horizontal: 12,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(6),
                                color: Colors.transparent,
                              ),
                              child: Text(
                                t,
                                style: TextStyle(
                                  fontSize: active ? 14.92 : 12,
                                  fontWeight: FontWeight.w700,
                                  color: active ? brandAlt : text,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 4),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: text,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 10),

            // -------- MAIN SCROLL ----------
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  await Future.wait([_loadTopIndices(), _loadEvents()]);
                },
                child: SingleChildScrollView(
                  controller: _scroll,
                  physics: const AlwaysScrollableScrollPhysics(
                    parent: BouncingScrollPhysics(),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 78),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // ===================== INDICES =====================
                        _SectionAnchor(anchorKey: _sectionKeys["Indices"]!),
                        _SectionHeader(
                          title: "Indices",
                          showViewAll: true,
                          onViewAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const IndicesListPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),

                        _indicesRow(
                          green: green,
                          red: red,
                          greenSoft: greenSoft,
                          redSoft: redSoft,
                          border: border,
                          text: text,
                          muted: muted,
                        ),

                        const SizedBox(height: 14),

                        // ===================== SNAP TRADE =====================
                        // _SectionAnchor(anchorKey: _sectionKeys["Snap Trade"]!),
                        // const _OnlyTitleHeader(title: "F&O Snap Trade"),
                        // const SizedBox(height: 8),

                        // GestureDetector(
                        //   onTap: () {},
                        //   child: Container(
                        //     height: 120,
                        //     decoration: BoxDecoration(
                        //       borderRadius: BorderRadius.circular(22),
                        //       border: Border.all(color: border, width: 1.5),
                        //       color: warmSurface, // right side beige base
                        //     ),
                        //     clipBehavior: Clip.antiAlias,
                        //     child: Row(
                        //       children: [
                        //         // ======================
                        //         // LEFT (Orange - ~70%)
                        //         // ======================
                        //         SizedBox(
                        //           width: MediaQuery.of(context).size.width * 0.70,
                        //           child: Stack(
                        //             children: [
                        //               Positioned.fill(
                        //                 child: Container(
                        //                   decoration: BoxDecoration(
                        //                     color: brandAlt, // orange
                        //                     borderRadius: const BorderRadius.only(topLeft: Radius.circular(22), bottomLeft: Radius.circular(22)),
                        //                   ),
                        //                 ),
                        //               ),

                        //               // ✅ Beige curve cut effect
                        //               Positioned(
                        //                 right: -70,
                        //                 top: 0,
                        //                 bottom: 0,
                        //                 child: Center(
                        //                   child: Container(
                        //                     width: 160,
                        //                     height: 160,
                        //                     decoration: BoxDecoration(
                        //                       color: warmSurface, // same as right background
                        //                       shape: BoxShape.circle,
                        //                     ),
                        //                   ),
                        //                 ),
                        //               ),

                        //               Padding(
                        //                 padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                        //                 child: Column(
                        //                   crossAxisAlignment: CrossAxisAlignment.start,
                        //                   mainAxisAlignment: MainAxisAlignment.center,
                        //                   children: const [
                        //                     Text(
                        //                       "Snap Trade",
                        //                       style: TextStyle(fontSize: 34, fontWeight: FontWeight.w800, color: Colors.white, height: 1.0),
                        //                     ),
                        //                     SizedBox(height: 6),
                        //                     Text(
                        //                       "Trade Index Derivatives in a\nSnap",
                        //                       style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Colors.white, height: 1.2),
                        //                     ),
                        //                   ],
                        //                 ),
                        //               ),
                        //             ],
                        //           ),
                        //         ),

                        //         // ======================
                        //         // RIGHT (Icon area)
                        //         // ======================
                        //         Expanded(
                        //           child: Container(
                        //             height: double.infinity,
                        //             padding: const EdgeInsets.only(right: 14),
                        //             decoration: BoxDecoration(
                        //               color: warmSurface,
                        //               borderRadius: const BorderRadius.only(topRight: Radius.circular(22), bottomRight: Radius.circular(22)),
                        //             ),
                        //             child: Align(
                        //               alignment: Alignment.centerRight,
                        //               child: Image.asset(AppAssets.expenseTrackerRupee, width: 88, height: 88, fit: BoxFit.contain),
                        //             ),
                        //           ),
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),

                        // const SizedBox(height: 14),

                        // // ===================== LIVE PULSE =====================
                        // _SectionAnchor(anchorKey: _sectionKeys["Live Pulse"]!),
                        // const _OnlyTitleHeader(title: "Live Pulse"),
                        // const SizedBox(height: 8),

                        // GestureDetector(
                        //   onTap: () {
                        //     Navigator.pushNamed(context, AppRoutes.livepulse);
                        //   },

                        //   child: Container(
                        //     decoration: BoxDecoration(
                        //       borderRadius: BorderRadius.circular(16),
                        //       border: Border.all(color: border, width: 1.5),
                        //       color: card,
                        //     ),
                        //     child: Column(
                        //       children: [
                        //         Padding(
                        //           padding: const EdgeInsets.all(12),
                        //           child: Row(
                        //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        //             children: [
                        //               Text(
                        //                 "Live Pulse",
                        //                 style: TextStyle(fontSize: 36, fontWeight: FontWeight.w800, color: brandAlt),
                        //               ),
                        //               Image.asset(AppAssets.stockChartRupee, height: 70, fit: BoxFit.contain),
                        //             ],
                        //           ),
                        //         ),
                        //         Container(
                        //           width: double.infinity,
                        //           height: 30,
                        //           decoration: BoxDecoration(
                        //             color: brandAlt,
                        //             borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(16), bottomRight: Radius.circular(16)),
                        //           ),
                        //         ),
                        //       ],
                        //     ),
                        //   ),
                        // ),

                        // const SizedBox(height: 14),

                        // ===================== SCREENERS =====================
                        _SectionAnchor(anchorKey: _sectionKeys["Screeners"]!),
                        const _OnlyTitleHeader(title: "Screeners"),
                        const SizedBox(height: 8),

                        GridView.builder(
                          itemCount: screeners.length,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.95,
                              ),
                          itemBuilder: (context, i) {
                            final item = screeners[i];
                            return _ScreenerCard(
                              title: item["title"] ?? "",
                              onTap: () {
                                final id = item["id"];

                                if (id == "1") {
                                  Navigator.pushNamed(
                                    context,
                                    AppRoutes.topGainersLosers,
                                  );
                                  return;
                                }

                                if (id == "2") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MarketFilterListPage(
                                            title: "Most Active",
                                            tabs: [
                                              MarketFilterTab(
                                                key: "MOST_ACTIVE",
                                                label: "Most Active",
                                              ),
                                            ],
                                          ),
                                    ),
                                  );
                                  return;
                                }

                                if (id == "6") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MarketFilterListPage(
                                            title: "52 Week High/Low",
                                            tabs: [
                                              MarketFilterTab(
                                                key: "52W_HIGH",
                                                label: "52W High",
                                              ),
                                              MarketFilterTab(
                                                key: "52W_LOW",
                                                label: "52W Low",
                                              ),
                                            ],
                                          ),
                                    ),
                                  );
                                  return;
                                }

                                if (id == "7") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const TodayPreopenMoversScreen(),
                                    ),
                                  );
                                  return;
                                }

                                if (id == "8") {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) =>
                                          const MostTradedCompaniesScreen(),
                                    ),
                                  );
                                  return;
                                }
                                if (id == "5") {
                                  showFiiDiiModal(context);
                                  return;
                                }
                              },
                              brand: brand,
                              border: border,
                              card: card,
                              text: text,
                            );
                          },
                        ),

                        const SizedBox(height: 14),

                        // ===================== EVENTS =====================
                        _SectionAnchor(anchorKey: _sectionKeys["Events"]!),
                        _SectionHeader(
                          title: "Events",
                          showViewAll: true,
                          onViewAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => CalendarScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),

                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: card,
                            borderRadius: BorderRadius.circular(17),
                            border: Border.all(color: border, width: 2),
                          ),
                          child: Row(
                            children: _eventTabs.map((t) {
                              final active = t == activeEventTab;
                              return Expanded(
                                child: GestureDetector(
                                  onTap: () =>
                                      setState(() => activeEventTab = t),
                                  child: Container(
                                    height: 26,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? (AppColors.isDark(context)
                                                ? const Color(0xFF2A220F)
                                                : const Color(0xFFFFE8B7))
                                          : Colors.transparent,
                                      borderRadius: BorderRadius.circular(20),
                                      border: active
                                          ? Border.all(color: brand, width: 2)
                                          : null,
                                    ),
                                    alignment: Alignment.center,
                                    child: Text(
                                      t,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.w700,
                                        color: active ? text : muted,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ),

                        const SizedBox(height: 10),
                        _eventContent(),

                        const SizedBox(height: 14),

                        // ===================== IPO =====================
                        _SectionAnchor(anchorKey: _sectionKeys["IPO"]!),
                        _SectionHeader(
                          title: "IPO",
                          showViewAll: true,
                          onViewAll: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) =>
                                    const IpoAnalyticsScreen(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 8),
                        const IpoAnalyticsMini(
                          limit: 5,
                          section: "upcoming", // ya "current" / "listed"
                        ),

                        const SizedBox(height: 14),

                        // ===================== OFS =====================
                        // _SectionAnchor(anchorKey: _sectionKeys["OFS"]!),
                        // _SectionHeader(
                        //   title: "OFS",
                        //   showViewAll: true,
                        //   onViewAll: () {},
                        // ),
                        // const SizedBox(height: 8),
                        // const OfsWidget(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* =========================================================
 * Small helper widgets
 * =======================================================*/

class _SectionAnchor extends StatelessWidget {
  const _SectionAnchor({required this.anchorKey});
  final Key anchorKey;

  @override
  Widget build(BuildContext context) => SizedBox(key: anchorKey, height: 1);
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.showViewAll,
    required this.onViewAll,
  });

  final String title;
  final bool showViewAll;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ),
        if (showViewAll)
          GestureDetector(
            onTap: onViewAll,
            child: Text(
              "View All",
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: brand,
              ),
            ),
          ),
      ],
    );
  }
}

class _OnlyTitleHeader extends StatelessWidget {
  const _OnlyTitleHeader({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ),
      ],
    );
  }
}

class _IndexCard extends StatelessWidget {
  const _IndexCard({
    required this.item,
    required this.isLast,
    required this.green,
    required this.red,
    required this.greenSoft,
    required this.redSoft,
    required this.border,
    required this.text,
    required this.muted,
  });

  final Map<String, dynamic> item;
  final bool isLast;
  final Color green;
  final Color red;
  final Color greenSoft;
  final Color redSoft;
  final Color border;
  final Color text;
  final Color muted;

  @override
  Widget build(BuildContext context) {
    final up = (item["up"] as bool?) ?? true;

    const double radius = 16;
    const double topBarH = 14;
    const double stroke = 1.5;

    final accent = up ? green : red;
    final bg = up ? greenSoft : redSoft;

    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        clipBehavior: Clip.hardEdge,
        children: [
          Positioned.fill(child: Container(color: bg)),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Container(height: topBarH, color: accent),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, topBarH + 10, 12, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "${item["name"]}",
                  style: TextStyle(
                    fontSize: 15.28,
                    fontWeight: FontWeight.w800,
                    color: text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  "${item["price"]}",
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: accent,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      up ? Icons.trending_up : Icons.trending_down,
                      size: 14,
                      color: accent,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "${item["changeAbs"]} (${item["changePct"]})",
                      style: TextStyle(
                        fontSize: 13.3,
                        fontWeight: FontWeight.w700,
                        color: accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Text(
                  "${item["date"]}",
                  style: TextStyle(fontSize: 11.75, color: muted),
                ),
              ],
            ),
          ),
          Positioned.fill(
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  border: Border.all(color: accent, width: stroke),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ScreenerCard extends StatelessWidget {
  const _ScreenerCard({
    required this.title,
    required this.onTap,
    required this.brand,
    required this.border,
    required this.card,
    required this.text,
  });

  final String title;
  final VoidCallback onTap;

  final Color brand;
  final Color border;
  final Color card;
  final Color text;

  @override
  Widget build(BuildContext context) {
    final white = AppColors.white;

    return Container(
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border, width: 1.5),
      ),
      child: Column(
        children: [
          Expanded(
            child: Container(
              width: double.infinity,
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: 8),
              decoration: BoxDecoration(
                color: brand,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  topRight: Radius.circular(18),
                ),
              ),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13.5,
                  height: 1.15,
                  fontWeight: FontWeight.w600,
                  color: white,
                ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "View",
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: brand,
                      ),
                    ),
                    Icon(Icons.chevron_right_rounded, size: 26, color: brand),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
