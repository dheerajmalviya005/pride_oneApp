// import 'package:flutter/material.dart';

// import '../../core/constants/assets.dart';
// import '../../core/constants/app_icons.dart';
// import '../../widgets/app_scaffold.dart';
// import '../../widgets/contact_card.dart';

// import 'calendar_component/color_calender.dart';
// import 'calendar_component/today_events.dart';
// import 'calendar_component/upcoming_events.dart';
// import 'calendar_component/past_events.dart';

// class CalendarScreen extends StatefulWidget {
//   const CalendarScreen({super.key});

//   @override
//   State<CalendarScreen> createState() => _CalendarScreenState();
// }

// class _CalendarScreenState extends State<CalendarScreen> {
//   String tab = CalendarTabs.items.first;

//   final List<Map<String, dynamic>> summary = const [
//     {"id": "found", "label": "Events Found", "value": 34},
//     {"id": "types", "label": "Events Types", "value": 8},
//     {"id": "total", "label": "Total Events", "value": 100},
//   ];

//   Widget _renderTab() {
//     if (tab == "Today") return const TodayEvents();
//     if (tab == "Upcoming") return const UpcomingEvents();
//     return const PastEvents();
//   }

//   @override
//   Widget build(BuildContext context) {
//     return AppScaffold(
//       title: "Calendar",
//       menuKey: "calendar",
//       child: SingleChildScrollView(
//         physics: const BouncingScrollPhysics(),
//         child: Padding(
//           padding: const EdgeInsets.all(14),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               const Text(
//                 "Calendar",
//                 style: TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                   color: CalendarColors.text,
//                 ),
//               ),

//               const SizedBox(height: 10),

//               // Summary Wrap (same)
//               Container(
//                 decoration: BoxDecoration(
//                   color: CalendarColors.white,
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(color: CalendarColors.border, width: 2),
//                 ),
//                 child: Row(
//                   children: List.generate(summary.length, (i) {
//                     final s = summary[i];
//                     final isLast = i == summary.length - 1;
//                     return Expanded(
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(vertical: 12),
//                         decoration: BoxDecoration(
//                           border: !isLast
//                               ? const Border(
//                                   right: BorderSide(
//                                     color: CalendarColors.border,
//                                     width: 1,
//                                   ),
//                                 )
//                               : null,
//                         ),
//                         child: Column(
//                           children: [
//                             Text(
//                               "${s["value"]}",
//                               style: const TextStyle(
//                                 fontSize: 25,
//                                 fontWeight: FontWeight.w500,
//                                 color: CalendarColors.text,
//                               ),
//                             ),
//                             const SizedBox(height: 2),
//                             Text(
//                               "${s["label"]}",
//                               textAlign: TextAlign.center,
//                               style: const TextStyle(
//                                 fontSize: 13,
//                                 color: CalendarColors.subText,
//                               ),
//                             ),
//                           ],
//                         ),
//                       ),
//                     );
//                   }),
//                 ),
//               ),

//               const SizedBox(height: 14),

//               // Segment Tabs (same)
//               Container(
//                 padding: const EdgeInsets.all(4),
//                 decoration: BoxDecoration(
//                   borderRadius: BorderRadius.circular(14),
//                   border: Border.all(color: const Color(0xFFFFEECC), width: 1),
//                 ),
//                 child: Row(
//                   children: CalendarTabs.items.map((t) {
//                     final active = tab == t;
//                     return Expanded(
//                       child: InkWell(
//                         borderRadius: BorderRadius.circular(12),
//                         onTap: () => setState(() => tab = t),
//                         child: Container(
//                           padding: const EdgeInsets.symmetric(vertical: 10),
//                           decoration: BoxDecoration(
//                             color: active
//                                 ? CalendarColors.brandSoft
//                                 : Colors.transparent,
//                             borderRadius: BorderRadius.circular(12),
//                             border: active
//                                 ? Border.all(
//                                     color: CalendarColors.border,
//                                     width: 1,
//                                   )
//                                 : null,
//                           ),
//                           child: Center(
//                             child: Text(
//                               t,
//                               style: TextStyle(
//                                 fontSize: 13,
//                                 fontWeight: FontWeight.w800,
//                                 color: active
//                                     ? CalendarColors.text
//                                     : Colors.black,
//                               ),
//                             ),
//                           ),
//                         ),
//                       ),
//                     );
//                   }).toList(),
//                 ),
//               ),

//               const SizedBox(height: 8),

//               // Section Title
//               Text(
//                 tab,
//                 style: const TextStyle(
//                   fontSize: 18,
//                   fontWeight: FontWeight.w700,
//                   color: CalendarColors.text,
//                 ),
//               ),

//               const SizedBox(height: 8),

//               _renderTab(),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }




import 'package:flutter/material.dart';

import '../../widgets/app_scaffold.dart';
import '../../services/user_service.dart';
import '../../widgets/loader.dart';

import 'calendar_component/color_calender.dart';
import 'calendar_component/calendar_models.dart';
import 'calendar_component/corporate_calendar_main.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String tab = CalendarTabs.items.first;

  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  String _error = "";

  final List<ResultCalendarItem> _items = [];

  final ScrollController _scroll = ScrollController();

  // NOTE: backend default page size (example: 20). UI me show nahi hota.
  // aap isko change nahi bhi karoge, pagination logic empty-list pe based hai.
  static const int _limit = 20;

  final List<Map<String, dynamic>> summary = [
    {"id": "found", "label": "Events Found", "value": 0},
    {"id": "types", "label": "Events Types", "value": 0},
    {"id": "total", "label": "Total Events", "value": 0},
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _loadData(reset: true);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_hasMore || _loading || _loadingMore) return;

    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 250) {
      _loadMore();
    }
  }

  Future<void> _loadData({required bool reset}) async {
    try {
      setState(() {
        _error = "";
        if (reset) {
          _loading = true;
          _hasMore = true;
        }
      });

      final skip = reset ? 0 : _items.length;

      final res = await UserService().getLatestResultCalendar(
        skip: skip,
        limit: _limit,
      );

      if (!res.containsKey('data')) {
        throw Exception("No 'data' key in response");
      }

      final data = res['data'];
      if (data is! Map || !data.containsKey('items')) {
        throw Exception("No items found in data");
      }

      final items = data['items'];
      if (items is! List) {
        throw Exception("Items is not a List: ${items.runtimeType}");
      }

      final newItems = items.map((item) {
        if (item is Map) {
          return ResultCalendarItem.fromJson(Map<String, dynamic>.from(item));
        }
        return ResultCalendarItem();
      }).toList();

      setState(() {
        if (reset) _items.clear();
        _items.addAll(newItems);

        // ✅ stop only when server returns empty list
        if (newItems.isEmpty) _hasMore = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    await _loadData(reset: false);
  }

  Future<void> _onRefresh() async {
    await _loadData(reset: true);
  }

  // --- filters ---
  List<ResultCalendarItem> _getTodayItems() {
    final today = DateTime.now();
    final todayStr = "${today.day} ${_getMonthAbbreviation(today.month)}";
    return _items.where((item) {
      if (item.date == null) return false;
      return item.date!.contains(todayStr);
    }).toList();
  }

  List<ResultCalendarItem> _getUpcomingItems() {
    final today = DateTime.now();
    return _items.where((item) {
      if (item.date == null) return false;
      final dateStr = item.date!;
      final dayMatch = RegExp(r'(\d+)').firstMatch(dateStr);
      if (dayMatch != null) {
        final day = int.tryParse(dayMatch.group(1) ?? '');
        if (day != null && day > today.day) return true;
      }
      return false;
    }).toList();
  }

  List<ResultCalendarItem> _getPastItems() {
    final today = DateTime.now();
    return _items.where((item) {
      if (item.date == null) return false;
      final dateStr = item.date!;
      final dayMatch = RegExp(r'(\d+)').firstMatch(dateStr);
      if (dayMatch != null) {
        final day = int.tryParse(dayMatch.group(1) ?? '');
        if (day != null && day < today.day) return true;
      }
      return false;
    }).toList();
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

  List<ResultCalendarItem> _activeList() {
    if (tab == "Today") return _getTodayItems();
    if (tab == "Upcoming") return _getUpcomingItems();
    return _getPastItems();
  }

  Map<String, dynamic> _toItemMap(ResultCalendarItem item) {
    return {
      "stockName": item.stockName,
      "stockShortName": item.stockShortName,
      "company": item.stockName ?? item.stockShortName,
      "type": item.resultType ?? item.eventType,
      "symbol": item.symbol,
      "mcSymbol": item.mcSymbol,
      "scId": item.scId,
      "ltp": item.price,
      "change": item.change,
      "changePct": item.priceChangePercent,
      "date": item.date,
      "announced": item.announced,
      "exDate": item.exDate,
      "exchange": item.exchange,
    };
  }

  Widget _buildBottomLoader() {
    if (!_hasMore) return const SizedBox(height: 18);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 18),
      child: Center(
        child: _loadingMore
            ? const SizedBox(
                height: 26,
                width: 26,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : const SizedBox(height: 26, width: 26), // reserve space
      ),
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red[200]!),
      ),
      child: Column(
        children: [
          const Icon(Icons.error, color: Colors.red, size: 40),
          const SizedBox(height: 10),
          const Text(
            "Error Loading Data",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Colors.red,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            _error,
            style: const TextStyle(color: Colors.red),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: () => _loadData(reset: true),
            style: ElevatedButton.styleFrom(
              backgroundColor: CalendarColors.brand,
            ),
            child: const Text("Retry", style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final todayCount = _getTodayItems().length;
    final upcomingCount = _getUpcomingItems().length;

    summary[0]["value"] = todayCount;
    summary[1]["value"] = upcomingCount;
    summary[2]["value"] = _items.length;

    final list = _activeList();

    return AppScaffold(
      title: "Calendar",
      menuKey: "calendar",
      child: RefreshIndicator(
        onRefresh: _onRefresh,
        child: CustomScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Calendar",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: CalendarColors.text,
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Summary
                    Container(
                      decoration: BoxDecoration(
                        color: CalendarColors.white,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: CalendarColors.border,
                          width: 2,
                        ),
                      ),
                      child: Row(
                        children: List.generate(summary.length, (i) {
                          final s = summary[i];
                          final isLast = i == summary.length - 1;
                          return Expanded(
                            child: Container(
                              padding:
                                  const EdgeInsets.symmetric(vertical: 12),
                              decoration: BoxDecoration(
                                border: !isLast
                                    ? const Border(
                                        right: BorderSide(
                                          color: CalendarColors.border,
                                          width: 1,
                                        ),
                                      )
                                    : null,
                              ),
                              child: Column(
                                children: [
                                  Text(
                                    _loading ? "..." : "${s["value"]}",
                                    style: const TextStyle(
                                      fontSize: 25,
                                      fontWeight: FontWeight.w500,
                                      color: CalendarColors.text,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    "${s["label"]}",
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: CalendarColors.subText,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Tabs
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: const Color(0xFFFFEECC),
                          width: 1,
                        ),
                      ),
                      child: Row(
                        children: CalendarTabs.items.map((t) {
                          final active = tab == t;
                          return Expanded(
                            child: InkWell(
                              borderRadius: BorderRadius.circular(12),
                              onTap: () {
                                setState(() => tab = t);
                                _scroll.animateTo(
                                  0,
                                  duration: const Duration(milliseconds: 250),
                                  curve: Curves.easeOut,
                                );
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? CalendarColors.brandSoft
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: active
                                      ? Border.all(
                                          color: CalendarColors.border,
                                          width: 1,
                                        )
                                      : null,
                                ),
                                child: Center(
                                  child: Text(
                                    t,
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w800,
                                      color: active
                                          ? CalendarColors.text
                                          : Colors.black,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ),

                    const SizedBox(height: 8),

                    Text(
                      tab,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: CalendarColors.text,
                      ),
                    ),
                    const SizedBox(height: 8),

                    if (_loading)
                      Column(
                        children: List.generate(
                          3,
                          (index) => Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: CalendarColors.white,
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: CalendarColors.border,
                                width: 2,
                              ),
                            ),
                            child: Row(
                              children: [
                                SkeletonCircle(size: 42),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      SkeletonLine(height: 14, width: 160),
                                      const SizedBox(height: 8),
                                      SkeletonLine(height: 10, width: 110),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 10),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    SkeletonLine(height: 14, width: 60),
                                    const SizedBox(height: 4),
                                    SkeletonLine(height: 10, width: 40),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else if (_error.isNotEmpty)
                      _buildError()
                    else if (list.isEmpty)
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: CalendarColors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: CalendarColors.border,
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            tab == "Today"
                                ? "No events for Today."
                                : tab == "Upcoming"
                                    ? "No upcoming events."
                                    : "No past events.",
                            style: TextStyle(
                              color: CalendarColors.subText,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),

            // LIST
            if (!_loading && _error.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      // bottom loader row
                      if (index == list.length) return _buildBottomLoader();

                      // ✅ VERY IMPORTANT: auto-load when last visible item builds
                      if (index == list.length - 1) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          _loadMore();
                        });
                      }

                      final item = list[index];
                      final itemMap = _toItemMap(item);

                      return CorporateCalendarMain(
                        item: itemMap,
                        index: index,
                        isLast: index == list.length - 1,
                      );
                    },
                    childCount: list.length + 1,
                  ),
                ),
              ),

            const SliverToBoxAdapter(child: SizedBox(height: 24)),
          ],
        ),
      ),
    );
  }
}

class CalendarTabs {
  static const List<String> items = ["Today", "Upcoming", "Past"];
}

