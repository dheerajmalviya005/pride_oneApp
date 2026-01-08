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
import 'calendar_component/today_events.dart';
import 'calendar_component/upcoming_events.dart';
import 'calendar_component/past_events.dart';
import 'calendar_component/calendar_models.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  String tab = CalendarTabs.items.first;
  bool _loading = true;
  String _error = "";
  List<ResultCalendarItem> _items = [];

  final List<Map<String, dynamic>> summary = [
    {"id": "found", "label": "Events Found", "value": 0},
    {"id": "types", "label": "Events Types", "value": 0},
    {"id": "total", "label": "Total Events", "value": 0},
  ];

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _loading = true;
        _error = "";
      });

      final res = await UserService().getLatestResultCalendar();

      print("API Response keys: ${res.keys.toList()}");

      if (res.containsKey('data')) {
        final data = res['data'];
        print("Data type: ${data.runtimeType}");

        if (data is Map && data.containsKey('items')) {
          final items = data['items'];
          print("Items type: ${items.runtimeType}");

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
              _items = calendarItems;
            });
            print("Loaded ${_items.length} items");
          } else {
            setState(() {
              _error = "Items is not a List: ${items.runtimeType}";
            });
          }
        } else {
          setState(() {
            _error = "No items found in data";
          });
        }
      } else {
        setState(() {
          _error = "No 'data' key in response";
        });
      }
    } catch (e) {
      print("Error loading calendar data: $e");
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _loading = false;
      });
    }
  }

  // Filter items based on date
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

      // Simple check: if date has higher day number than today
      final dateStr = item.date!;
      final dayMatch = RegExp(r'(\d+)').firstMatch(dateStr);
      if (dayMatch != null) {
        final day = int.tryParse(dayMatch.group(1) ?? '');
        if (day != null && day > today.day) {
          return true;
        }
      }
      return false;
    }).toList();
  }

  List<ResultCalendarItem> _getPastItems() {
    final today = DateTime.now();

    return _items.where((item) {
      if (item.date == null) return false;

      // Simple check: if date has lower day number than today
      final dateStr = item.date!;
      final dayMatch = RegExp(r'(\d+)').firstMatch(dateStr);
      if (dayMatch != null) {
        final day = int.tryParse(dayMatch.group(1) ?? '');
        if (day != null && day < today.day) {
          return true;
        }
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

  Widget _renderTab() {
    if (_loading) {
      return _buildSkeletonLoader();
    }

    if (_error.isNotEmpty) {
      return _buildError();
    }

    if (tab == "Today") return TodayEvents(items: _getTodayItems());
    if (tab == "Upcoming") return UpcomingEvents(items: _getUpcomingItems());
    return PastEvents(items: _getPastItems());
  }

  Widget _buildSkeletonLoader() {
    return Column(
      children: List.generate(
        3,
        (index) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: CalendarColors.white,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: CalendarColors.border, width: 2),
          ),
          child: Row(
            children: [
              SkeletonCircle(size: 42),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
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
            onPressed: _loadData,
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
    // Update summary with actual counts
    final todayCount = _getTodayItems().length;
    final upcomingCount = _getUpcomingItems().length;

    summary[0]["value"] = todayCount;
    summary[1]["value"] = upcomingCount;
    summary[2]["value"] = _items.length;

    return AppScaffold(
      title: "Calendar",
      menuKey: "calendar",
      child: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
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

                // Summary Wrap (dynamic)
                Container(
                  decoration: BoxDecoration(
                    color: CalendarColors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: CalendarColors.border, width: 2),
                  ),
                  child: Row(
                    children: List.generate(summary.length, (i) {
                      final s = summary[i];
                      final isLast = i == summary.length - 1;
                      return Expanded(
                        child: Container(
                          padding: const EdgeInsets.symmetric(vertical: 12),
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

                // Segment Tabs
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
                          onTap: () => setState(() => tab = t),
                          child: Container(
                            padding: const EdgeInsets.symmetric(vertical: 10),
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

                // Section Title
                Text(
                  tab,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: CalendarColors.text,
                  ),
                ),

                const SizedBox(height: 8),

                _renderTab(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class CalendarTabs {
  static const List<String> items = ["Today", "Upcoming", "Past"];
}
