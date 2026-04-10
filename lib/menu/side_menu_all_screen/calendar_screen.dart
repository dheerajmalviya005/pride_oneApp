import 'package:flutter/material.dart';

import '../../widgets/app_scaffold.dart';
import '../../services/user_service.dart';
import '../../widgets/loader.dart';
import '../../core/constants/colors.dart';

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
  DateTime? _selectedFromDate;
  DateTime? _selectedToDate;

  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = true;

  String _error = "";

  final List<ResultCalendarItem> _items = [];
  final ScrollController _scroll = ScrollController();

  static const int _limit = 20;
  int _page = 1;
  int _totalItems = 0;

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

    if (!_scroll.hasClients) return;

    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 250) {
      _loadMore();
    }
  }

  String _apiFilterForTab(String currentTab) {
    return currentTab == "Today" ? "today" : "upcoming";
  }

Future<void> _loadData({required bool reset}) async {
  try {
    setState(() {
      _error = "";
      if (reset) {
        _loading = true;
        _loadingMore = false;
        _hasMore = true;
        _page = 1;
        _totalItems = 0;
        _items.clear();
      }
    });

    final filter = _apiFilterForTab(tab);

    final res = await UserService().getLatestResultCalendar(
      page: _page,
      limit: _limit,
      filter: filter,
    );

    final List<ResultCalendarItem> newItems = _extractItemsFromResponse(res);

    final pagination = res["pagination"] as Map<String, dynamic>?;
    final totalItems = (pagination?["total_items"] as num?)?.toInt() ?? 0;
    final totalPages = (pagination?["total_pages"] as num?)?.toInt() ?? 0;
    final currentPage = (pagination?["page"] as num?)?.toInt() ?? _page;

    final merged = _removeDuplicates([
      ..._items,
      ...newItems,
    ]);

    if (!mounted) return;

    setState(() {
      _items
        ..clear()
        ..addAll(merged);

      _totalItems = totalItems;

      if (totalPages > 0) {
        _hasMore = currentPage < totalPages;
      } else if (totalItems > 0) {
        _hasMore = _items.length < totalItems;
      } else {
        _hasMore = newItems.length == _limit;
      }

      if (_hasMore) {
        _page = currentPage + 1;
      }
    });
  } catch (e) {
    if (!mounted) return;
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

  List<ResultCalendarItem> _extractItemsFromResponse(Map<String, dynamic> res) {
    if (!res.containsKey('data')) {
      throw Exception("No 'data' key in response");
    }

    final data = res['data'];

    if (data is Map && data.containsKey('items')) {
      final items = data['items'];
      if (items is List) {
        return items.map((item) {
          if (item is Map) {
            return ResultCalendarItem.fromJson(
              Map<String, dynamic>.from(item),
            );
          }
          return ResultCalendarItem();
        }).toList();
      }
    }

    if (data is List) {
      return data.map((item) {
        if (item is Map) {
          return ResultCalendarItem.fromJson(
            Map<String, dynamic>.from(item),
          );
        }
        return ResultCalendarItem();
      }).toList();
    }

    return [];
  }

  List<ResultCalendarItem> _removeDuplicates(List<ResultCalendarItem> items) {
    final seen = <String>{};
    final unique = <ResultCalendarItem>[];

    for (final item in items) {
      final key =
          "${(item.symbol ?? item.mcSymbol ?? item.scId ?? "").toUpperCase()}|"
          "${(item.stockName ?? item.stockShortName ?? "").toUpperCase()}|"
          "${(item.resultType ?? item.eventType ?? "").toUpperCase()}|"
          "${item.date ?? ""}|"
          "${item.exDate ?? ""}";

      if (!seen.contains(key)) {
        seen.add(key);
        unique.add(item);
      }
    }

    return unique;
  }

  Future<void> _loadMore() async {
    if (!_hasMore || _loadingMore || _loading) return;
    setState(() => _loadingMore = true);
    await _loadData(reset: false);
  }

  Future<void> _onRefresh() async {
    await _loadData(reset: true);
  }

  DateTime? _parseItemDate(String? value) {
    if (value == null || value.trim().isEmpty) return null;

    final clean = value.trim();

    final direct = DateTime.tryParse(clean);
    if (direct != null) {
      return DateTime(direct.year, direct.month, direct.day);
    }

    final match1 = RegExp(r'^(\d{1,2})\s+([A-Za-z]{3,9})(?:\s+(\d{4}))?$')
        .firstMatch(clean);
    if (match1 != null) {
      final day = int.tryParse(match1.group(1) ?? '');
      final monStr = match1.group(2) ?? '';
      final year = int.tryParse(match1.group(3) ?? '') ?? DateTime.now().year;

      if (day != null) {
        final month = _monthFromName(monStr);
        if (month != null) {
          return DateTime(year, month, day);
        }
      }
    }

    final match2 =
        RegExp(r'^(\d{1,2})[-/](\d{1,2})[-/](\d{4})$').firstMatch(clean);
    if (match2 != null) {
      final day = int.tryParse(match2.group(1) ?? '');
      final month = int.tryParse(match2.group(2) ?? '');
      final year = int.tryParse(match2.group(3) ?? '');
      if (day != null && month != null && year != null) {
        return DateTime(year, month, day);
      }
    }

    return null;
  }

  int? _monthFromName(String monStr) {
    switch (monStr.toLowerCase()) {
      case "jan":
      case "january":
        return 1;
      case "feb":
      case "february":
        return 2;
      case "mar":
      case "march":
        return 3;
      case "apr":
      case "april":
        return 4;
      case "may":
        return 5;
      case "jun":
      case "june":
        return 6;
      case "jul":
      case "july":
        return 7;
      case "aug":
      case "august":
        return 8;
      case "sep":
      case "sept":
      case "september":
        return 9;
      case "oct":
      case "october":
        return 10;
      case "nov":
      case "november":
        return 11;
      case "dec":
      case "december":
        return 12;
    }
    return null;
  }

  List<ResultCalendarItem> _getTodayItems() {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    return _items.where((item) {
      final itemDate =
          _parseItemDate(item.date ?? item.announced ?? item.exDate);
      if (itemDate == null) return false;

      final normalized = DateTime(itemDate.year, itemDate.month, itemDate.day);
      return normalized == normalizedToday;
    }).toList();
  }

  List<ResultCalendarItem> _getUpcomingItems() {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);

    return _items.where((item) {
      final itemDate =
          _parseItemDate(item.date ?? item.announced ?? item.exDate);
      if (itemDate == null) return true;

      final normalized = DateTime(itemDate.year, itemDate.month, itemDate.day);
      return normalized != normalizedToday;
    }).toList();
  }

  List<ResultCalendarItem> _activeList() {
    final base = tab == "Today" ? _getTodayItems() : _getUpcomingItems();
    return _applyDateFilter(base);
  }

  Map<String, dynamic> _toItemMap(ResultCalendarItem item) {
    return {
      "stockName": item.stockName,
      "stockShortName": item.stockShortName,
      "company": item.stockName ?? item.stockShortName,
      "type": item.resultType ?? item.eventType,
      "resultType": item.resultType,
      "eventType": item.eventType,
      "symbol": item.symbol,
      "mcSymbol": item.mcSymbol,
      "scId": item.scId,
      "ltp": item.price,
      "price": item.price,
      "change": item.change,
      "changePct": item.priceChangePercent,
      "priceChangePercent": item.priceChangePercent,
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
            : const SizedBox(height: 26, width: 26),
      ),
    );
  }

  String _fmtDate(DateTime date) {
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
    return "${date.day} ${months[date.month - 1]} ${date.year}";
  }

  List<ResultCalendarItem> _applyDateFilter(List<ResultCalendarItem> items) {
    if (_selectedFromDate == null && _selectedToDate == null) return items;

    return items.where((item) {
      final itemDate =
          _parseItemDate(item.date ?? item.announced ?? item.exDate);
      if (itemDate == null) return false;

      final normalized = DateTime(itemDate.year, itemDate.month, itemDate.day);

      if (_selectedFromDate != null) {
        final from = DateTime(
          _selectedFromDate!.year,
          _selectedFromDate!.month,
          _selectedFromDate!.day,
        );
        if (normalized.isBefore(from)) return false;
      }

      if (_selectedToDate != null) {
        final to = DateTime(
          _selectedToDate!.year,
          _selectedToDate!.month,
          _selectedToDate!.day,
        );
        if (normalized.isAfter(to)) return false;
      }

      return true;
    }).toList();
  }

  Future<void> _openDateFilterSheet() async {
    DateTime? tempFrom = _selectedFromDate;
    DateTime? tempTo = _selectedToDate;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            Future<void> pickFrom() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: tempFrom ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setSheetState(() => tempFrom = picked);
              }
            }

            Future<void> pickTo() async {
              final picked = await showDatePicker(
                context: context,
                initialDate: tempTo ?? tempFrom ?? DateTime.now(),
                firstDate: DateTime(2020),
                lastDate: DateTime(2100),
              );
              if (picked != null) {
                setSheetState(() => tempTo = picked);
              }
            }

            return SafeArea(
              top: false,
              child: Container(
                padding: EdgeInsets.fromLTRB(
                  16,
                  14,
                  16,
                  16 + MediaQuery.of(context).viewInsets.bottom,
                ),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 42,
                        height: 5,
                        decoration: BoxDecoration(
                          color: AppColors.border(context),
                          borderRadius: BorderRadius.circular(100),
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    Text(
                      "Date Filter",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 14),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: pickFrom,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.date_range, color: AppColors.text(context)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tempFrom == null
                                    ? "Select from date"
                                    : _fmtDate(tempFrom!),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: tempFrom == null
                                      ? AppColors.textMuted(context)
                                      : AppColors.text(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: pickTo,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: AppColors.border(context)),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.event, color: AppColors.text(context)),
                            const SizedBox(width: 10),
                            Expanded(
                              child: Text(
                                tempTo == null
                                    ? "Select to date"
                                    : _fmtDate(tempTo!),
                                style: TextStyle(
                                  fontSize: 14,
                                  color: tempTo == null
                                      ? AppColors.textMuted(context)
                                      : AppColors.text(context),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _selectedFromDate = null;
                                _selectedToDate = null;
                              });
                              Navigator.pop(context);
                            },
                            child: const Text("Clear"),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () {
                              setState(() {
                                _selectedFromDate = tempFrom;
                                _selectedToDate = tempTo;
                              });
                              Navigator.pop(context);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: CalendarColors.brand,
                            ),
                            child: const Text(
                              "Apply",
                              style: TextStyle(color: Colors.white),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildError() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? Colors.red.withOpacity(0.1)
            : Colors.red[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.red),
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

    final typeSet = _items
        .map((e) => (e.resultType ?? e.eventType ?? "").trim())
        .where((e) => e.isNotEmpty)
        .toSet();

    summary[0]["value"] = tab == "Today" ? todayCount : upcomingCount;
    summary[1]["value"] = typeSet.length;
    summary[2]["value"] = _totalItems > 0 ? _totalItems : _items.length;

    final list = _activeList();

    return AppScaffold(
      title: "Result Calendar",
      menuKey: "corp_calendar",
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
                    Text(
                      " Stocks",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    // const SizedBox(height: 10),
                    // Container(
                    //   decoration: BoxDecoration(
                    //     color: AppColors.card(context),
                    //     borderRadius: BorderRadius.circular(14),
                    //     border: Border.all(
                    //       color: AppColors.border(context),
                    //       width: 2,
                    //     ),
                    //   ),
                    //   child: Row(
                    //     children: List.generate(summary.length, (i) {
                    //       final s = summary[i];
                    //       final isLast = i == summary.length - 1;
                    //       return Expanded(
                    //         child: Container(
                    //           padding: const EdgeInsets.symmetric(vertical: 12),
                    //           decoration: BoxDecoration(
                    //             border: !isLast
                    //                 ? Border(
                    //                     right: BorderSide(
                    //                       color: AppColors.border(context),
                    //                       width: 1,
                    //                     ),
                    //                   )
                    //                 : null,
                    //           ),
                    //           child: Column(
                    //             children: [
                    //               Text(
                    //                 _loading ? "..." : "${s["value"]}",
                    //                 style: TextStyle(
                    //                   fontSize: 25,
                    //                   fontWeight: FontWeight.w500,
                    //                   color: AppColors.text(context),
                    //                 ),
                    //               ),
                    //               const SizedBox(height: 2),
                    //               Text(
                    //                 "${s["label"]}",
                    //                 textAlign: TextAlign.center,
                    //                 style: TextStyle(
                    //                   fontSize: 13,
                    //                   color: AppColors.textMuted(context),
                    //                 ),
                    //               ),
                    //             ],
                    //           ),
                    //         ),
                    //       );
                    //     }),
                    //   ),
                    // ),
                    const SizedBox(height: 14),
                    Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.border(context),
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
                                if (tab == t) return;
                                setState(() => tab = t);
                                _loadData(reset: true);
                                if (_scroll.hasClients) {
                                  _scroll.animateTo(
                                    0,
                                    duration: const Duration(milliseconds: 250),
                                    curve: Curves.easeOut,
                                  );
                                }
                              },
                              child: Container(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 10),
                                decoration: BoxDecoration(
                                  color: active
                                      ? CalendarColors.brandSoft
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(12),
                                  border: active
                                      ? Border.all(
                                          color: AppColors.border(context),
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
                                          ? AppColors.text(context)
                                          : AppColors.textMuted(context),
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
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            tab,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text(context),
                            ),
                          ),
                        ),
                        InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: _openDateFilterSheet,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: AppColors.border(context),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.filter_alt_outlined,
                                  size: 18,
                                  color: AppColors.text(context),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  (_selectedFromDate != null ||
                                          _selectedToDate != null)
                                      ? "Filtered"
                                      : "Filter",
                                  style: TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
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
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: AppColors.border(context),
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
                          color: AppColors.card(context),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: AppColors.border(context),
                            width: 2,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            tab == "Today"
                                ? "No events for Today."
                                : "No upcoming events.",
                            style: TextStyle(
                              color: AppColors.textMuted(context),
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            if (!_loading && _error.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index == list.length) return _buildBottomLoader();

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
  static const List<String> items = ["Today", "Upcoming"];
}