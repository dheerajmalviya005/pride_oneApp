import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../widgets/app_scaffold.dart';
import '../../services/user_service.dart';

/* ================================
  LOGO URL
================================ */
const String LOGO_BASE_URL = "https://pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$LOGO_BASE_URL$safe.png";
}

/* ================================
  LOGO
================================ */
class PrideLogo extends StatelessWidget {
  final String symbol;
  final String company;
  final double size;

  const PrideLogo({
    super.key,
    required this.symbol,
    required this.company,
    this.size = 34,
  });

  String _initials() {
    final name = company.trim();
    if (name.isEmpty) {
      final s = symbol.trim();
      if (s.isEmpty) return "NA";
      return s.substring(0, 1).toUpperCase();
    }

    final parts = name
        .split(RegExp(r'\s+'))
        .where((e) => e.trim().isNotEmpty)
        .toList();

    if (parts.isEmpty) return "NA";
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }

    final first = parts[0].substring(0, 1).toUpperCase();
    final second = parts[1].substring(0, 1).toUpperCase();
    return "$first$second";
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7),
        borderRadius: BorderRadius.circular(size),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(),
        style: TextStyle(
          fontSize: size * 0.26,
          fontWeight: FontWeight.w900,
          color: const Color(0xFF111827),
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = buildLogoUrl(symbol);

    return SizedBox(
      width: size,
      height: size,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(size),
        child: CachedNetworkImage(
          imageUrl: url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          placeholder: (context, url) => _placeholder(),
          errorWidget: (context, url, error) => _placeholder(),
          httpHeaders: const {'Accept': 'image/*'},
          cacheKey: url,
          maxWidthDiskCache: (size * MediaQuery.of(context).devicePixelRatio)
              .round(),
          maxHeightDiskCache: (size * MediaQuery.of(context).devicePixelRatio)
              .round(),
        ),
      ),
    );
  }
}

/* ================================
  MODEL
================================ */
class CorporateActionItem {
  final String symbol;
  final String desc;
  final String dt;
  final String? exchsdisstime;
  final String? attachUrl;
  final String? attachText;
  final String fileSize;
  final String isin;
  final String company;
  final String seqId;
  final bool hasXbrl;

  final String? eventType;
  final DateTime dtObj;

  final String? exDateRaw;
  final DateTime? exDateObj;
  final String exDate;

  final ImageProvider logo;
  final List<double> series;
  final String date;
  final String time;

  CorporateActionItem({
    required this.symbol,
    required this.desc,
    required this.dt,
    required this.exchsdisstime,
    required this.attachUrl,
    required this.attachText,
    required this.fileSize,
    required this.isin,
    required this.company,
    required this.seqId,
    required this.hasXbrl,
    required this.logo,
    required this.series,
    required this.date,
    required this.time,
    required this.dtObj,
    required this.exDate,
    required this.exDateRaw,
    required this.exDateObj,
    this.eventType,
  });

  static CorporateActionItem fromJson(
    Map<String, dynamic> j, {
    required ImageProvider logo,
  }) {
    final isNewSchema =
        j.containsKey('stockName') ||
        j.containsKey('announcementDate') ||
        j.containsKey('eventType') ||
        j.containsKey('scDid') ||
        j.containsKey('symbol') ||
        j.containsKey('exDate') ||
        j.containsKey('ex_date');

    final exDateRaw =
        (j['exDate'] ?? j['ex_date'] ?? j['exdate'] ?? j['ExDate'] ?? '')
            .toString()
            .trim();

    final DateTime? exParsed = exDateRaw.isEmpty
        ? null
        : _tryParseAnyDateNullable(exDateRaw);

    if (isNewSchema) {
      final companyName = (j['stockName'] ?? j['company'] ?? j['name'] ?? '')
          .toString()
          .trim();

      final symbol = (j['symbol'] ?? j['scDid'] ?? '').toString().trim();
      final eventType = (j['eventType'] ?? '').toString().trim();

      final dtRaw = (j['announcementDate'] ?? j['disp_date'] ?? j['dt'] ?? '')
          .toString()
          .trim();

      final announcementParsed = _parseAnyDate(dtRaw);
      final effectiveDate = exParsed ?? announcementParsed;

      final dateStr = _formatDate(effectiveDate);
      final timeStr = _formatTime(effectiveDate);

      final remarks = (j['remarks'] ?? '').toString().trim();
      final summary = (j['summary'] ?? '').toString().trim();

      final desc = (remarks.isNotEmpty && remarks != "-")
          ? remarks
          : (summary.isNotEmpty && summary != "-")
          ? summary
          : (eventType.isNotEmpty ? eventType : "—");

      final seed =
          (symbol.isNotEmpty
                  ? symbol
                  : (j['scDid'] ?? j['stockName'] ?? j['url'] ?? ''))
              .toString();

      final series = _makeSeries(seed);

      return CorporateActionItem(
        symbol: symbol,
        desc: desc,
        dt: dtRaw,
        exchsdisstime: null,
        attachUrl: j['attach_url']?.toString(),
        attachText: j['attach_text']?.toString(),
        fileSize: (j['file_size'] ?? '—').toString(),
        isin: (j['isin'] ?? '—').toString(),
        company: companyName,
        seqId: (j['scId'] ?? j['seq_id'] ?? '').toString(),
        hasXbrl: j['hasXbrl'] == true,
        logo: logo,
        series: series,
        date: dateStr,
        time: timeStr,
        dtObj: effectiveDate,
        exDate: exParsed != null ? _formatDate(exParsed) : "—",
        exDateRaw: exDateRaw.isEmpty ? null : exDateRaw,
        exDateObj: exParsed,
        eventType: eventType.isEmpty ? null : eventType,
      );
    }

    final dtRaw = (j['dt'] ?? '').toString().trim();
    final parsed = _parseDt(dtRaw);
    final effectiveDate = exParsed ?? parsed;

    final dateStr = _formatDate(effectiveDate);
    final timeStr = _formatTime(effectiveDate);

    final symbol = (j['symbol'] ?? '').toString().trim();
    final seed = (j['seq_id'] ?? symbol).toString();
    final series = _makeSeries(seed);

    return CorporateActionItem(
      symbol: symbol,
      desc: (j['desc'] ?? '').toString(),
      dt: dtRaw,
      exchsdisstime: j['exchsdisstime']?.toString(),
      attachUrl: j['attach_url']?.toString(),
      attachText: j['attach_text']?.toString(),
      fileSize: (j['file_size'] ?? '—').toString(),
      isin: (j['isin'] ?? '—').toString(),
      company: (j['company'] ?? '').toString(),
      seqId: (j['seq_id'] ?? '').toString(),
      hasXbrl: j['hasXbrl'] == true,
      logo: logo,
      series: series,
      date: dateStr,
      time: timeStr,
      dtObj: effectiveDate,
      exDate: exParsed != null ? _formatDate(exParsed) : "—",
      exDateRaw: exDateRaw.isEmpty ? null : exDateRaw,
      exDateObj: exParsed,
      eventType: (j['eventType'] ?? '').toString().trim().isEmpty
          ? null
          : (j['eventType'] ?? '').toString().trim(),
    );
  }
}

/* ================================
  HELPERS
================================ */
DateTime _parseDt(String s) {
  try {
    final x = s.trim();
    if (x.isEmpty) return DateTime.now();

    final normalized = x.replaceAll('T', ' ').replaceAll('Z', '').trim();
    final parts = normalized.split(RegExp(r'\s+'));

    final d = parts[0].split('-').map((e) => int.tryParse(e) ?? 0).toList();

    int h = 0;
    int m = 0;
    int sec = 0;

    if (parts.length > 1) {
      final t = parts[1].split(':').map((e) => int.tryParse(e) ?? 0).toList();
      if (t.isNotEmpty) h = t[0];
      if (t.length > 1) m = t[1];
      if (t.length > 2) sec = t[2];
    }

    if (d.length >= 3 && d[0] > 0 && d[1] > 0 && d[2] > 0) {
      return DateTime(d[0], d[1], d[2], h, m, sec);
    }
    return DateTime.now();
  } catch (_) {
    return DateTime.now();
  }
}

DateTime _parseAnyDate(String s) {
  final nullable = _tryParseAnyDateNullable(s);
  return nullable ?? DateTime.now();
}

DateTime? _tryParseAnyDateNullable(String s) {
  final x = s.trim();
  if (x.isEmpty) return null;

  final normalized = x
      .replaceAll('T', ' ')
      .replaceAll('Z', '')
      .replaceAll(',', ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  if (normalized.contains('/')) {
    final first = normalized.split(' ').first;
    final p = first.split('/');
    if (p.length == 3) {
      final dd = int.tryParse(p[0]) ?? 1;
      final mm = int.tryParse(p[1]) ?? 1;
      final yy = int.tryParse(p[2]) ?? DateTime.now().year;

      int hh = 0;
      int min = 0;
      int sec = 0;

      if (normalized.contains(' ')) {
        final timePart = normalized.split(' ').skip(1).join(' ');
        final t = timePart.split(':').map((e) => int.tryParse(e) ?? 0).toList();
        if (t.isNotEmpty) hh = t[0];
        if (t.length > 1) min = t[1];
        if (t.length > 2) sec = t[2];
      }

      return DateTime(yy, mm, dd, hh, min, sec);
    }
  }

  final parts = normalized.split(RegExp(r'\s+'));
  if (parts.length >= 3) {
    final dd = int.tryParse(parts[0]) ?? 1;
    final mm = _monthToInt(parts[1]);
    final yy = int.tryParse(parts[2]) ?? DateTime.now().year;

    if (mm >= 1 && mm <= 12) {
      int hh = 0;
      int min = 0;
      int sec = 0;

      if (parts.length >= 4) {
        final timePart = parts.sublist(3).join(' ');
        final t = timePart.split(':').map((e) => int.tryParse(e) ?? 0).toList();
        if (t.isNotEmpty) hh = t[0];
        if (t.length > 1) min = t[1];
        if (t.length > 2) sec = t[2];
      }

      return DateTime(yy, mm, dd, hh, min, sec);
    }
  }

  try {
    return DateTime.parse(normalized);
  } catch (_) {
    return null;
  }
}

int _monthToInt(String m) {
  final x = m.toLowerCase();
  const map = {
    "jan": 1,
    "feb": 2,
    "mar": 3,
    "apr": 4,
    "may": 5,
    "jun": 6,
    "jul": 7,
    "aug": 8,
    "sep": 9,
    "oct": 10,
    "nov": 11,
    "dec": 12,
  };
  final key = x.length >= 3 ? x.substring(0, 3) : x;
  return map[key] ?? 0;
}

String _formatDate(DateTime dt) {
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
  final m = (dt.month >= 1 && dt.month <= 12) ? months[dt.month - 1] : "—";
  final dd = dt.day.toString().padLeft(2, '0');
  return "$dd $m ${dt.year}";
}

String _formatTime(DateTime dt) {
  if (dt.hour == 0 && dt.minute == 0 && dt.second == 0) {
    return "—";
  }

  int h = dt.hour;
  final ampm = h >= 12 ? "PM" : "AM";
  h = h % 12;
  if (h == 0) h = 12;
  final mm = dt.minute.toString().padLeft(2, '0');
  return "$h:$mm $ampm";
}

bool _isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

DateTime _startOfDay(DateTime x) => DateTime(x.year, x.month, x.day);

List<double> _makeSeries(String seed) {
  final hash = seed.codeUnits.fold<int>(0, (a, b) => a + b);
  final r = Random(hash);

  double v = 8 + r.nextDouble() * 3.0;
  final out = <double>[];
  for (int i = 0; i < 10; i++) {
    v += (r.nextDouble() - 0.5) * 1.4;
    v = v.clamp(6.5, 13.5);
    out.add(double.parse(v.toStringAsFixed(2)));
  }
  return out;
}

/* ================================
  SCREEN
================================ */
class CorporateActionsScreen extends StatefulWidget {
  const CorporateActionsScreen({super.key});

  @override
  State<CorporateActionsScreen> createState() => _CorporateActionsScreenState();
}

class _CorporateActionsScreenState extends State<CorporateActionsScreen> {
  final _svc = UserService();

  final ImageProvider corporateLogo = const AssetImage(
    AppAssets.corporateActions,
  );

  final ScrollController _scroll = ScrollController();

  static const int _apiPageSize = 50;

  int _page = 1;

  bool _loading = true;
  bool _pageLoading = false;
  bool _hasMore = true;

  String _err = "";
  List<CorporateActionItem> _items = [];

  String _eventFilter = "All";
  DateTime? _dateFrom;
  DateTime? _dateTo;

  String _normalizeEventType(String value) {
    return value
        .toLowerCase()
        .replaceAll('&', '-')
        .replaceAll('/', '-')
        .replaceAll('_', ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  static const List<String> _eventFilters = [
    "All",
    "AGM-EGM",
    "Announcement",
    "Board Meeting",
    "Bonus",
    "Dividend - Interim",
    "Splits",
  ];

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _fetch(reset: true);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scroll.hasClients) return;
    final pos = _scroll.position;
    final nearBottom = pos.pixels >= (pos.maxScrollExtent - 220);

    if (nearBottom && !_loading && !_pageLoading && _hasMore && _err.isEmpty) {
      _fetch(reset: false);
    }
  }

  List<dynamic> _extractList(Map<String, dynamic> res) {
    if (res["data"] is List) return List<dynamic>.from(res["data"]);
    if (res["items"] is List) return List<dynamic>.from(res["items"]);

    if (res["data"] is Map) {
      final dataObj = Map<String, dynamic>.from(res["data"]);
      if (dataObj["items"] is List) return List<dynamic>.from(dataObj["items"]);
      if (dataObj["data"] is List) return List<dynamic>.from(dataObj["data"]);
      if (dataObj["results"] is List) {
        return List<dynamic>.from(dataObj["results"]);
      }
    }

    if (res["results"] is List) return List<dynamic>.from(res["results"]);
    return <dynamic>[];
  }

  String _extractSearchableEvent(CorporateActionItem item) {
    final event = _normalizeEventType(item.eventType ?? "");
    if (event.isNotEmpty) return event;

    final desc = _normalizeEventType(item.desc);
    return desc;
  }

  bool _matchesEventFilter(CorporateActionItem item, String selected) {
    if (selected == "all") return true;

    final hay = _extractSearchableEvent(item);

    if (selected == "agm-egm") {
      return hay.contains("agm-egm") ||
          hay.contains("agm egm") ||
          hay.contains("agm / egm") ||
          hay.contains("agm") ||
          hay.contains("egm");
    }

    if (selected == "board meeting") {
      return hay.contains("board meeting");
    }

    if (selected == "announcement") {
      return hay.contains("announcement");
    }

    if (selected == "bonus") {
      return hay.contains("bonus");
    }

    if (selected == "dividend - interim") {
      return hay.contains("dividend - interim") ||
          hay.contains("dividend interim") ||
          hay.contains("dividend-interim") ||
          hay.contains("interim dividend");
    }

    if (selected == "splits") {
      return hay.contains("split") ||
          hay.contains("splits") ||
          hay.contains("stock split");
    }

    return hay.contains(selected);
  }

  bool _isCurrentItem(CorporateActionItem item) {
    final today = _startOfDay(DateTime.now());
    final effective = item.exDateObj ?? item.dtObj;
    final itemDay = _startOfDay(effective);
    return !itemDay.isBefore(today);
  }

  void _sortCorporateActions(List<CorporateActionItem> list) {
    final today = _startOfDay(DateTime.now());

    list.sort((a, b) {
      final aDate = _startOfDay(a.exDateObj ?? a.dtObj);
      final bDate = _startOfDay(b.exDateObj ?? b.dtObj);

      final aIsToday = _isSameDay(aDate, today);
      final bIsToday = _isSameDay(bDate, today);

      if (aIsToday && !bIsToday) return -1;
      if (!aIsToday && bIsToday) return 1;

      return aDate.compareTo(bDate);
    });
  }

  Future<void> _fetch({required bool reset}) async {
    try {
      if (reset) {
        setState(() {
          _loading = true;
          _pageLoading = false;
          _err = "";
          _page = 1;
          _hasMore = true;
          _items = [];
        });
      } else {
        setState(() {
          _pageLoading = true;
          _err = "";
        });
      }

      final res = await _svc.getLatestCorporateActions(
        page: _page,
        pageSize: _apiPageSize,
        eventType: null, // filter local side pe hoga
      );

      final rawList = _extractList(res);

      final fetchedItems = rawList
          .whereType<Map>()
          .map(
            (m) => CorporateActionItem.fromJson(
              Map<String, dynamic>.from(m),
              logo: corporateLogo,
            ),
          )
          .toList();

      // Sirf current date aur future date ka data
      final currentAndUpcoming = fetchedItems.where(_isCurrentItem).toList();

      if (!mounted) return;

      setState(() {
        if (reset) {
          _items = currentAndUpcoming;
        } else {
          _items = [..._items, ...currentAndUpcoming];
        }

        _sortCorporateActions(_items);

        _page = _page + 1;

        // hasMore raw api list ke basis pe decide karo
        _hasMore = rawList.length >= _apiPageSize;

        _loading = false;
        _pageLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _err = e.toString();
        _loading = false;
        _pageLoading = false;
      });
    }
  }

  List<CorporateActionItem> _applyFilters(List<CorporateActionItem> src) {
    Iterable<CorporateActionItem> out = src;

    // always today + upcoming only
    out = out.where(_isCurrentItem);

    // event filter
    final selected = _normalizeEventType(_eventFilter);
    if (selected != "all") {
      out = out.where((x) => _matchesEventFilter(x, selected));
    }

    // from date
    if (_dateFrom != null) {
      final from = DateTime(_dateFrom!.year, _dateFrom!.month, _dateFrom!.day);
      out = out.where((x) {
        final d = _startOfDay(x.exDateObj ?? x.dtObj);
        return !d.isBefore(from);
      });
    }

    // to date
    if (_dateTo != null) {
      final to = DateTime(_dateTo!.year, _dateTo!.month, _dateTo!.day);
      out = out.where((x) {
        final d = _startOfDay(x.exDateObj ?? x.dtObj);
        return !d.isAfter(to);
      });
    }

    final result = out.toList();
    _sortCorporateActions(result);
    return result;
  }

  Future<void> _openDateFilterSheet() async {
    DateTime? tempFrom = _dateFrom;
    DateTime? tempTo = _dateTo;

    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        final isDark = AppColors.isDark(ctx);

        Future<void> pickFrom() async {
          final d = await showDatePicker(
            context: ctx,
            initialDate: tempFrom ?? DateTime.now(),
            firstDate: DateTime(2020),
            lastDate: DateTime(2035),
          );
          if (d != null) {
            tempFrom = d;
            (ctx as Element).markNeedsBuild();
          }
        }

        Future<void> pickTo() async {
          final d = await showDatePicker(
            context: ctx,
            initialDate: tempTo ?? (tempFrom ?? DateTime.now()),
            firstDate: DateTime(2020),
            lastDate: DateTime(2035),
          );
          if (d != null) {
            tempTo = d;
            (ctx as Element).markNeedsBuild();
          }
        }

        String fmt(DateTime? d) {
          if (d == null) return "Select";
          return "${d.day.toString().padLeft(2, '0')}-${d.month.toString().padLeft(2, '0')}-${d.year}";
        }

        return Padding(
          padding: EdgeInsets.only(
            left: 14,
            right: 14,
            top: 14,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 14,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: SizedBox(
                  width: 44,
                  height: 4,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF3A3A3A)
                          : const Color(0xFFE5E7EB),
                      borderRadius: const BorderRadius.all(Radius.circular(99)),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Filter by Date",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w900,
                  color: AppColors.text(ctx),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _DateTile(
                      label: "From",
                      value: fmt(tempFrom),
                      onTap: pickFrom,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _DateTile(
                      label: "To",
                      value: fmt(tempTo),
                      onTap: pickTo,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        setState(() {
                          _dateFrom = null;
                          _dateTo = null;
                        });
                        Navigator.pop(ctx);
                      },
                      child: Text(
                        "Clear",
                        style: TextStyle(color: AppColors.text(ctx)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      onPressed: () {
                        setState(() {
                          _dateFrom = tempFrom;
                          _dateTo = tempTo;
                        });
                        Navigator.pop(ctx);
                      },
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
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filtered = _applyFilters(_items);
    final count = filtered.length.toString();

    return AppScaffold(
      title: "Corporate Actions",
      menuKey: "corp_actions",
      child: RefreshIndicator(
        onRefresh: () => _fetch(reset: true),
        child: SingleChildScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 10),
                _EventFilterBar(
                  items: _eventFilters,
                  value: _eventFilter,
                  onChange: (v) {
                    setState(() {
                      _eventFilter = v;
                    });
                  },
                ),
                const SizedBox(height: 10),
                _TitleRow(
                  title: "Announcements",
                  count: count,
                  onFilter: _openDateFilterSheet,
                ),
                const SizedBox(height: 10),
                if (_loading) ...[
                  _SkeletonCard(),
                  const SizedBox(height: 12),
                  _SkeletonCard(),
                  const SizedBox(height: 12),
                  _SkeletonCard(),
                ] else if (_err.isNotEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFF1F1),
                      border: Border.all(color: const Color(0xFFFCA5A5)),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            _err,
                            style: const TextStyle(
                              color: Color(0xFF991B1B),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: () => _fetch(reset: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.primary,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              "Retry",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w900,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else if (filtered.isEmpty) ...[
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF6F7F9),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Text(
                      "No current corporate actions found.",
                      style: TextStyle(
                        color: Color(0xFF0E1116),
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ] else ...[
                  ...filtered.map(
                    (it) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _AnnouncementCard(item: it),
                    ),
                  ),
                  if (_pageLoading)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(child: CircularProgressIndicator()),
                    )
                  else if (!_hasMore && filtered.isNotEmpty)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Center(
                        child: Text(
                          "No more data",
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: Color(0xFF6B6E75),
                          ),
                        ),
                      ),
                    ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ================================
  FILTER CHIPS
================================ */
class _EventFilterBar extends StatelessWidget {
  final List<String> items;
  final String value;
  final ValueChanged<String> onChange;

  const _EventFilterBar({
    required this.items,
    required this.value,
    required this.onChange,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: items.map((t) {
          final active = value == t;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: InkWell(
              borderRadius: BorderRadius.circular(18),
              onTap: () => onChange(t),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: active
                      ? const Color(0xFFFDAF17)
                      : (isDark
                            ? const Color(0xFF23262B)
                            : const Color(0xFFF2F4F7)),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Text(
                  t,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w800,
                    color: active ? Colors.white : AppColors.text(context),
                  ),
                ),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }
}

/* ================================
  TITLE ROW
================================ */
class _TitleRow extends StatelessWidget {
  final String title;
  final String count;
  final VoidCallback onFilter;

  const _TitleRow({
    required this.title,
    required this.count,
    required this.onFilter,
  });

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
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: text,
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          height: 23,
          decoration: BoxDecoration(
            color: brand,
            borderRadius: BorderRadius.circular(14),
          ),
          alignment: Alignment.center,
          child: Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w800,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onFilter,
          borderRadius: BorderRadius.circular(16),
          child: SizedBox(
            width: 32,
            height: 32,
            child: Center(
              child: SvgPicture.asset(
                AppAssets.SvgPicture,
                width: 22,
                height: 22,
                colorFilter: const ColorFilter.mode(
                  Color(0xFFFDAF17),
                  BlendMode.srcIn,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/* ================================
  CARD
================================ */
class _AnnouncementCard extends StatefulWidget {
  final CorporateActionItem item;

  const _AnnouncementCard({required this.item});

  @override
  State<_AnnouncementCard> createState() => _AnnouncementCardState();
}

class _AnnouncementCardState extends State<_AnnouncementCard>
    with SingleTickerProviderStateMixin {
  bool _expanded = false;

  Widget _infoRow(
    BuildContext context, {
    required String label,
    required String value,
    int maxLines = 3,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 88,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.textMuted(context),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value.isEmpty ? "—" : value,
              maxLines: maxLines,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: AppColors.text(context),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final isDark = AppColors.isDark(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card(context),
        border: Border.all(
          color: isDark ? const Color(0xFF3A3120) : const Color(0xFFFFF0CD),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 56,
                  height: 56,
                  child: Center(
                    child: PrideLogo(
                      symbol: item.symbol,
                      company: item.company,
                      size: 52,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.company,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 14.24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text(context),
                          height: 1.15,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF23262B)
                                  : const Color(0xFFF6F7F9),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.symbol.isEmpty ? "—" : item.symbol,
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w900,
                                color: AppColors.text(context),
                                letterSpacing: 0.2,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: item.hasXbrl
                                  ? const Color(0xFFE8F7ED)
                                  : const Color(0xFFFFF2CC),
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              item.hasXbrl ? "XBRL" : "NON-XBRL",
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w900,
                                color: item.hasXbrl
                                    ? const Color(0xFF22C55E)
                                    : const Color(0xFF8A5B00),
                              ),
                            ),
                          ),
                          if ((item.eventType ?? "").isNotEmpty)
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                item.eventType!,
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.w900,
                                  color: Color(0xFF1D4ED8),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      item.exDate,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.time,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w400,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 6),
                    InkWell(
                      onTap: () {
                        setState(() => _expanded = !_expanded);
                      },
                      borderRadius: BorderRadius.circular(20),
                      child: Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF23262B)
                              : const Color(0xFFF6F7F9),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _expanded
                              ? Icons.keyboard_arrow_up
                              : Icons.keyboard_arrow_down,
                          size: 20,
                          color: AppColors.text(context),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          AnimatedCrossFade(
            firstChild: const SizedBox.shrink(),
            secondChild: Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF23262B)
                    : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isDark
                      ? const Color(0xFF34373C)
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Column(
                children: [
                  _infoRow(
                    context,
                    label: "Description",
                    value: item.desc,
                    maxLines: 8,
                  ),
                  _infoRow(
                    context,
                    label: "Ex Date",
                    value: item.exDate,
                    maxLines: 1,
                  ),
                  _infoRow(
                    context,
                    label: "ISIN",
                    value: item.isin,
                    maxLines: 2,
                  ),
                  _infoRow(
                    context,
                    label: "File Size",
                    value: item.fileSize,
                    maxLines: 1,
                  ),
                  _infoRow(
                    context,
                    label: "Sequence ID",
                    value: item.seqId,
                    maxLines: 1,
                  ),
                  _infoRow(
                    context,
                    label: "Date",
                    value: item.date,
                    maxLines: 1,
                  ),
                  _infoRow(
                    context,
                    label: "Time",
                    value: item.time,
                    maxLines: 1,
                  ),
                  if ((item.attachText ?? '').isNotEmpty)
                    _infoRow(
                      context,
                      label: "Attachment",
                      value: item.attachText!,
                      maxLines: 2,
                    ),
                ],
              ),
            ),
            crossFadeState: _expanded
                ? CrossFadeState.showSecond
                : CrossFadeState.showFirst,
            duration: const Duration(milliseconds: 220),
          ),
        ],
      ),
    );
  }
}

/* ================================
  DATE TILE
================================ */
class _DateTile extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onTap;

  const _DateTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF23262B) : const Color(0xFFF6F7F9),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w900,
                color: AppColors.text(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================================
  SKELETON
================================ */
class _SkeletonCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF23262B)
            : const Color(0xFFF6F7F9),
        borderRadius: BorderRadius.circular(16),
      ),
    );
  }
}
