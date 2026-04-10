import 'package:flutter/material.dart';

import '../../../widgets/app_scaffold.dart';
import '../../../widgets/loader.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../services/user_service.dart';

class IndicesListPage extends StatefulWidget {
  const IndicesListPage({super.key});

  @override
  State<IndicesListPage> createState() => _IndicesListPageState();
}

class _IndicesListPageState extends State<IndicesListPage> {
  final _svc = UserService();

  bool _loading = true;
  String? _err;
  List<Map<String, dynamic>> _items = const [];

  static const List<int> _indexIds = [
    59, 1, 2, 3, 5, 6, 7, 8, //
    9, 10, 11, 12, 13, 14, 15, 16, 18, 19,
  ];

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _loading = true;
        _err = null;
      });
    } else {
      setState(() => _err = null);
    }

    try {
      final res = await _svc.getMarketAndSectors(indices: _indexIds);
      final raw = (res["indices"] as List?) ?? const [];

      final mapped = raw
          .map((e) => _mapIndexToUi(Map<String, dynamic>.from(e)))
          .toList();

      // ✅ only 20 items max
      setState(() {
        _items = mapped.take(20).toList();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _err = e.toString();
      });
    }
  }

String _n2(num? v) => ((v ?? 0).toDouble()).toStringAsFixed(2);

double? _toDouble(dynamic v) {
  if (v == null) return null;
  if (v is num) return v.toDouble();
  return double.tryParse(v.toString().trim());
}

String _fmtDate(String? isoOrDate) {
  if (isoOrDate == null || isoOrDate.trim().isEmpty) return "";

  DateTime? dt = DateTime.tryParse(isoOrDate.trim());
  dt ??= DateTime.tryParse("${isoOrDate.trim()}T00:00:00");
  if (dt == null) return isoOrDate;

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

Map<String, dynamic> _mapIndexToUi(Map<String, dynamic> x) {
  final name = (x["name"] ?? "").toString();
  final last = _toDouble(x["last"]);

  final List hist = (x["historical"] as List?) ?? const [];

  double? prevClose;
  if (hist.isNotEmpty) {
    final first = hist.first;
    if (first is Map) {
      final firstMap = Map<String, dynamic>.from(first);
      prevClose = _toDouble(firstMap["last"]);
    }
  }

  prevClose ??= _toDouble(x["open"]);

  final changeAbs =
      (last != null && prevClose != null) ? (last - prevClose) : null;

  final changePct =
      (last != null && prevClose != null && prevClose != 0)
          ? ((last - prevClose) / prevClose) * 100
          : null;

  final up = (changeAbs ?? 0) >= 0;

  final dateStr = _fmtDate(
    (x["interval_start"] ?? x["trade_date"])?.toString(),
  );

  return {
    "name": name,
    "price": last != null ? _n2(last) : "--",
    "prevClose": prevClose != null ? _n2(prevClose) : "--",
    "changeAbs": changeAbs != null ? changeAbs.abs().toStringAsFixed(2) : null,
    "changePct": changePct != null ? changePct.abs().toStringAsFixed(2) : null,
    "up": up,
    "date": dateStr,
  };
}



  Widget _skeletonList() {
    return ListView.separated(
      physics: const NeverScrollableScrollPhysics(),
      padding: EdgeInsets.zero,
      itemCount: 10,
      separatorBuilder: (_, __) => Divider(
        height: 1,
        thickness: 1,
        color: AppColors.isDark(context)
            ? const Color(0xFF2A2A2A)
            : const Color(0xFFE8E8E8),
      ),
      itemBuilder: (_, __) {
        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          child: Row(
            children: const [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: 14, radius: 6, width: 130),
                    SizedBox(height: 8),
                    SkeletonBox(height: 10, radius: 6, width: 110),
                  ],
                ),
              ),
              SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  SkeletonBox(height: 14, radius: 6, width: 72),
                  SizedBox(height: 8),
                  SkeletonBox(height: 10, radius: 6, width: 88),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _errorBox(Color border, Color text) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.card(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: border, width: 1),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                "Failed to load indices",
                style: TextStyle(fontWeight: FontWeight.w800, color: text),
              ),
            ),
            TextButton(
              onPressed: () => _load(showLoader: true),
              child: const Text("Retry"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final border = AppColors.isDark(context)
        ? const Color(0xFF2A2A2A)
        : const Color(0xFFE8E8E8);

    final green = AppColors.success(context);
    final red = AppColors.danger(context);

    return AppScaffold(
      title: "Indices List",
      menuKey: "market",
      child: Column(
        children: [
          // ✅ top divider like screenshot
          Divider(height: 1, thickness: 1, color: border),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => _load(showLoader: false),
              child: _loading
                  ? _skeletonList()
                  : (_err != null)
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [_errorBox(border, text)],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _items.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, thickness: 1, color: border),
                      itemBuilder: (context, i) {
                        final it = _items[i];
                        final up = (it["up"] as bool?) ?? true;

                        final price = (it["price"] ?? "--").toString();
                        final name = (it["name"] ?? "").toString();
                        final date = (it["date"] ?? "").toString();

                        final chAbs = it["changeAbs"];
                        final chPct = it["changePct"];

                        final changeText = (chAbs != null && chPct != null)
                            ? "${up ? "+" : "-"}$chAbs (${up ? "+" : "-"}$chPct%)"
                            : "--";

                        final accent = up ? green : red;

                        return InkWell(
                          onTap: () {},
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                // LEFT
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 12.8,
                                          fontWeight: FontWeight.w900,
                                          color: text,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        date,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 10.5,
                                          fontWeight: FontWeight.w600,
                                          color: muted.withOpacity(0.9),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),

                                const SizedBox(width: 12),

                                // RIGHT
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      price,
                                      style: TextStyle(
                                        fontSize: 13.2,
                                        fontWeight: FontWeight.w900,
                                        color: text,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          up
                                              ? AppIcons.featherTrendingUp
                                              : Icons.trending_down,
                                          size: 14,
                                          color: accent,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          changeText,
                                          style: TextStyle(
                                            fontSize: 10.8,
                                            fontWeight: FontWeight.w800,
                                            color: accent,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }
}
