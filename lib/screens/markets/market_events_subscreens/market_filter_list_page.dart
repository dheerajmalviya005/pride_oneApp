import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../widgets/app_scaffold.dart';
import '../../../widgets/loader.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/assets.dart';
import '../../../services/user_service.dart';
import '../../markets/market_events_subscreens/top_gainers_losers_subscreens/stock_tooltip.dart';

const String _logoBaseUrl = "https://pridecons.com/api/v1/static/logo/";

String _buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$_logoBaseUrl$safe.png";
}

class _MiniLogo extends StatelessWidget {
  final String symbol;
  final double size;

  const _MiniLogo({required this.symbol, this.size = 34});

  String _initials() {
    final s = symbol.trim();
    if (s.isEmpty) return "NA";
    return s.length <= 3 ? s.toUpperCase() : s.substring(0, 3).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: Image.network(
        _buildLogoUrl(symbol),
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) {
          return Container(
            width: size,
            height: size,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF2A2A2A) : const Color(0xFFF2F4F7),
              borderRadius: BorderRadius.circular(size),
            ),
            child: Text(
              _initials(),
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                color: AppColors.text(context),
              ),
            ),
          );
        },
      ),
    );
  }
}

class MarketFilterTab {
  final String key;
  final String label;

  const MarketFilterTab({required this.key, required this.label});
}

class MarketFilterItem {
  final int tokenId;
  final String symbol;
  final String companyName;
  final String series;
  final double price;
  final double prevClose;
  final double changeAbs;
  final double changePct;
  final DateTime? time;

  const MarketFilterItem({
    required this.tokenId,
    required this.symbol,
    required this.companyName,
    required this.series,
    required this.price,
    required this.prevClose,
    required this.changeAbs,
    required this.changePct,
    required this.time,
  });

  static double _toD(dynamic v) {
    final n = v is num ? v.toDouble() : double.tryParse(v?.toString() ?? "");
    return (n == null || !n.isFinite) ? 0.0 : n;
  }

  static int _toI(dynamic v) {
    final n = v is num ? v.toInt() : int.tryParse(v?.toString() ?? "");
    return n ?? 0;
  }

  static DateTime? _toDt(dynamic v) {
    final s = (v ?? "").toString().trim();
    if (s.isEmpty) return null;
    try {
      final dt = DateTime.parse(s);
      return dt.isUtc ? dt.toLocal() : dt;
    } catch (_) {
      return null;
    }
  }

  factory MarketFilterItem.fromJson(Map<String, dynamic> j) {
    final prevClose = _toD(j["prev_close"]);
    final price = _toD(j["last_price"] ?? j["price"] ?? j["ltp"]);
    final pct = _toD(j["change_pct"] ?? j["pct_change"]);
    final changeAbs = price - prevClose;

    return MarketFilterItem(
      tokenId: _toI(j["token_id"]),
      symbol: (j["symbol"] ?? "").toString().trim(),
      companyName: (j["company_name"] ?? "").toString().trim(),
      series: (j["series"] ?? "").toString().trim(),
      price: price,
      prevClose: prevClose,
      changeAbs: changeAbs,
      changePct: pct,
      time: _toDt(j["interval_start"] ?? j["trade_date"]),
    );
  }
}

class MarketFilterListPage extends StatefulWidget {
  final String title;
  final List<MarketFilterTab> tabs;

  const MarketFilterListPage({
    super.key,
    required this.title,
    required this.tabs,
  });

  @override
  State<MarketFilterListPage> createState() => _MarketFilterListPageState();
}

class _MarketFilterListPageState extends State<MarketFilterListPage> {
  final UserService _svc = UserService();

  bool _loading = true;
  String _err = "";
  String _selectedIndex = "NIFTY50";
  late String _selectedFilter;

  List<MarketFilterItem> _items = [];
  int _count = 0;
  String _latestTradeDate = "";

  @override
  void initState() {
    super.initState();
    _selectedFilter = widget.tabs.first.key;
    _load();
  }

  Future<void> _load({bool showLoader = true}) async {
    if (showLoader) {
      setState(() {
        _loading = true;
        _err = "";
      });
    } else {
      setState(() => _err = "");
    }

    try {
      final res = await _svc.getPreopenMovers(
        index: _selectedIndex,
        filterType: _selectedFilter,
        limit: 50,
      );

      final raw = (res["data"] is List) ? (res["data"] as List) : const [];
      final mapped = raw
          .whereType<Map>()
          .map((e) => MarketFilterItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      setState(() {
        _items = mapped;
        _count = (res["count"] is num)
            ? (res["count"] as num).toInt()
            : int.tryParse((res["count"] ?? "0").toString()) ?? mapped.length;
        _latestTradeDate = (res["latest_trade_date"] ?? "").toString();
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _loading = false;
        _err = e.toString().replaceFirst("Exception: ", "");
      });
    }
  }

  String _n2(num? v) => ((v ?? 0).toDouble()).toStringAsFixed(2);

  String _fmtDate(DateTime? dt) {
    if (dt == null) return "";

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
              SkeletonBox(height: 38, width: 38, radius: 19),
              SizedBox(width: 10),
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
                _err.isEmpty ? "Failed to load data" : _err,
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

  Future<String?> _openIndexSheet(BuildContext context, String current) async {
    const items = ["NIFTY50", "NIFTY100", "NIFTY500"];
    final isDark = AppColors.isDark(context);

    return showModalBottomSheet<String>(
      context: context,
      backgroundColor: AppColors.card(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 6),
              Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF3A3A3A)
                      : const Color(0xFFE5E7EB),
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 14),
              Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Select Index",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: AppColors.text(context),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              ...items.map((t) {
                final active = t == current;
                return ListTile(
                  title: Text(
                    t,
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: active
                          ? AppColors.primary
                          : AppColors.text(context),
                    ),
                  ),
                  trailing: active
                      ? const Icon(Icons.check_circle, color: AppColors.primary)
                      : null,
                  onTap: () => Navigator.pop(ctx, t),
                );
              }),
            ],
          ),
        );
      },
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
    final brand = AppColors.primary;

    return AppScaffold(
      title: widget.title,
      menuKey: "market",
      child: Column(
        children: [
          if (widget.tabs.length > 1)
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(17),
                  border: Border.all(color: border, width: 1.5),
                ),
                child: Row(
                  children: widget.tabs.map((t) {
                    final active = t.key == _selectedFilter;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (_selectedFilter == t.key) return;
                          setState(() => _selectedFilter = t.key);
                          _load();
                        },
                        child: Container(
                          height: 34,
                          decoration: BoxDecoration(
                            color: active
                                ? (AppColors.isDark(context)
                                      ? const Color(0xFF2A220F)
                                      : const Color(0xFFFFE8B7))
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(20),
                            border: active
                                ? Border.all(color: brand, width: 1.5)
                                : null,
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            t.label,
                            style: TextStyle(
                              fontSize: 12.5,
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
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_latestTradeDate.isNotEmpty)
                        Text(
                          "Trade Date: $_latestTradeDate",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      const SizedBox(height: 4),
                    ],
                  ),
                ),
                InkWell(
                  onTap: () async {
                    final v = await _openIndexSheet(context, _selectedIndex);
                    if (v != null && v != _selectedIndex) {
                      setState(() => _selectedIndex = v);
                      _load();
                    }
                  },
                  borderRadius: BorderRadius.circular(14),
                  child: SizedBox(
                    width: 34,
                    height: 34,
                    child: Center(
                      child: SvgPicture.asset(
                        AppAssets.SvgPicture,
                        width: 22,
                        height: 22,
                        colorFilter: ColorFilter.mode(brand, BlendMode.srcIn),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Divider(height: 1, thickness: 1, color: border),

          Expanded(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => _load(showLoader: false),
              child: _loading
                  ? _skeletonList()
                  : (_err.isNotEmpty)
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [_errorBox(border, text)],
                    )
                  : _items.isEmpty
                  ? ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        Padding(
                          padding: const EdgeInsets.all(12),
                          child: Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(color: border),
                            ),
                            child: Text(
                              "No data found",
                              style: TextStyle(
                                fontWeight: FontWeight.w800,
                                color: text,
                              ),
                            ),
                          ),
                        ),
                      ],
                    )
                  : ListView.separated(
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: EdgeInsets.zero,
                      itemCount: _items.length,
                      separatorBuilder: (_, __) =>
                          Divider(height: 1, thickness: 1, color: border),
                      itemBuilder: (context, i) {
                        final it = _items[i];
                        final up = it.changeAbs >= 0;
                        final accent = up ? green : red;

                        final name = it.companyName.isNotEmpty
                            ? it.companyName
                            : it.symbol;
                        final date = _fmtDate(it.time);
                        final changeText =
                            "${up ? "+" : "-"}${_n2(it.changeAbs.abs())} (${up ? "+" : "-"}${_n2(it.changePct.abs())}%)";

                        return InkWell(
                          onTap: () {
                            showMarketFilterStockTooltip(
                              context,
                              item: it,
                              logo: _MiniLogo(symbol: it.symbol, size: 38),
                            );
                          },
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                _MiniLogo(symbol: it.symbol, size: 38),
                                const SizedBox(width: 10),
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
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      _n2(it.price),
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
