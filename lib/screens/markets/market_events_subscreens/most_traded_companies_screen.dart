import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/assets.dart';
import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../services/user_service.dart';
import '../../markets/market_events_subscreens/top_gainers_losers_subscreens/stock_tooltip.dart';

/* ================================
  LOGO
================================ */
const String LOGO_BASE_URL = "https://pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$LOGO_BASE_URL$safe.png";
}

class PrideLogo extends StatelessWidget {
  final String symbol;
  final double size;

  const PrideLogo({super.key, required this.symbol, this.size = 34});

  String _initials() {
    final s = symbol.trim();
    if (s.isEmpty) return "NA";
    return s.length <= 3 ? s.toUpperCase() : s.substring(0, 3).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final url = buildLogoUrl(symbol);
    final isDark = AppColors.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(size),
      child: Image.network(
        url,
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
                fontSize: 11,
                fontWeight: FontWeight.w900,
                color: AppColors.text(context),
                letterSpacing: 0.4,
              ),
            ),
          );
        },
      ),
    );
  }
}

/* ================================
  MODEL
================================ */

class MostTradedCompanyItem {
  final int tokenId;
  final String symbol;
  final String companyName;
  final String series;
  final double lastPrice;
  final double prevClose;
  final double changeAbs;
  final double changePct;
  final double volume;
  final double turnover;
  final DateTime? tradeTime;

  MostTradedCompanyItem({
    required this.tokenId,
    required this.symbol,
    required this.companyName,
    required this.series,
    required this.lastPrice,
    required this.prevClose,
    required this.changeAbs,
    required this.changePct,
    required this.volume,
    required this.turnover,
    required this.tradeTime,
  });

  static double _toD(dynamic v) {
    final n = (v is num) ? v.toDouble() : double.tryParse(v?.toString() ?? "");
    return (n == null || !n.isFinite) ? 0.0 : n;
  }

  static int _toI(dynamic v) {
    final n = (v is num) ? v.toInt() : int.tryParse(v?.toString() ?? "");
    return n ?? 0;
  }

  static DateTime? _toDt(dynamic v) {
    final s = (v ?? "").toString().trim();
    if (s.isEmpty) return null;
    try {
      return DateTime.parse(s);
    } catch (_) {
      return null;
    }
  }

  factory MostTradedCompanyItem.fromJson(Map<String, dynamic> j) {
    final prevClose = _toD(j["prev_close"]);
    final lastPrice = _toD(j["last_price"]);
    final changeAbs = _toD(j["change_abs"]);
    final fallbackChange = lastPrice - prevClose;

    return MostTradedCompanyItem(
      tokenId: _toI(j["token_id"]),
      symbol: (j["symbol"] ?? "").toString().trim(),
      companyName: (j["company_name"] ?? "").toString(),
      series: (j["series"] ?? "").toString(),
      lastPrice: lastPrice,
      prevClose: prevClose,
      changeAbs: changeAbs == 0 ? fallbackChange : changeAbs,
      changePct: _toD(j["change_pct"]),
      volume: _toD(j["volume"]),
      turnover: _toD(j["turnover"]),
      tradeTime: _toDt(j["interval_start"]),
    );
  }
}

/* ================================
  SCREEN
================================ */

class MostTradedCompaniesScreen extends StatefulWidget {
  const MostTradedCompaniesScreen({super.key});

  @override
  State<MostTradedCompaniesScreen> createState() =>
      _MostTradedCompaniesScreenState();
}

class _MostTradedCompaniesScreenState extends State<MostTradedCompaniesScreen> {
  final _svc = UserService();

  String selectedIndex = "ALL";
  String selectedFilter = "ALL";

  bool _loading = true;
  String _err = "";

  String _latestTradeDate = "";
  int _count = 0;

  List<MostTradedCompanyItem> _items = [];

  @override
  void initState() {
    super.initState();
    _load();
  }

  List<dynamic> _asList(dynamic v) {
    if (v is List) return v;
    return const <dynamic>[];
  }

  Future<void> _load() async {
    try {
      setState(() {
        _loading = true;
        _err = "";
      });

      final res = await _svc.getMostTradedCompanies(
        index: selectedIndex,
        filterType: selectedFilter,
        limit: 50,
      );

      _latestTradeDate = (res["latest_trade_date"] ?? "").toString();

      _count = (res["count"] is num)
          ? (res["count"] as num).toInt()
          : int.tryParse((res["count"] ?? "0").toString()) ?? 0;

      final raw = _asList(res["data"]);

      final parsed = raw
          .whereType<Map>()
          .map(
            (m) => MostTradedCompanyItem.fromJson(Map<String, dynamic>.from(m)),
          )
          .toList();

      setState(() {
        _items = parsed;
      });
    } catch (e) {
      setState(() {
        _err = e.toString().replaceFirst("Exception: ", "");
      });
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  String _formatCompact(double value) {
    if (value >= 10000000) {
      return "${(value / 10000000).toStringAsFixed(2)} Cr";
    }
    if (value >= 100000) {
      return "${(value / 100000).toStringAsFixed(2)} L";
    }
    if (value >= 1000) {
      return "${(value / 1000).toStringAsFixed(2)} K";
    }
    return value.toStringAsFixed(0);
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final border = AppColors.border(context);
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    return AppScaffold(
      title: "Most Traded/Companies",
      menuKey: "most_traded_companies",
      child: RefreshIndicator(
        onRefresh: _load,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Most Traded/Companies",
                          style: TextStyle(
                            fontSize: 16.23,
                            fontWeight: FontWeight.w800,
                            color: text,
                          ),
                        ),
                        if (_latestTradeDate.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            "Trade Date: $_latestTradeDate",
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: muted,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () async {
                      final result = await _openMostTradedFilterSheet(
                        context,
                        currentIndex: selectedIndex,
                        currentFilter: selectedFilter,
                      );

                      if (result != null) {
                        final newIndex = result["index"] ?? selectedIndex;
                        final newFilter = result["filter"] ?? selectedFilter;

                        if (newIndex != selectedIndex ||
                            newFilter != selectedFilter) {
                          setState(() {
                            selectedIndex = newIndex;
                            selectedFilter = newFilter;
                          });
                          _load();
                        }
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

              const SizedBox(height: 10),

              Row(
                children: [
                  _InfoChip(label: "Index: $selectedIndex"),
                  const SizedBox(width: 8),
                  _InfoChip(label: "Type: $selectedFilter"),
                ],
              ),

              const SizedBox(height: 10),

              Expanded(
                child: _loading
                    ? const _LoaderList()
                    : _err.isNotEmpty
                    ? _ErrorBox(err: _err)
                    : _items.isEmpty
                    ? _EmptyBox(
                        title: "No data found",
                        subtitle:
                            "Index: $selectedIndex | Type: $selectedFilter",
                      )
                    : Column(
                        children: [
                          _CountRow(label: "Companies", count: _count),
                          const SizedBox(height: 6),
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                              itemCount: _items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 0),
                              itemBuilder: (_, i) {
                                final item = _items[i];
                                final isUp = item.changePct >= 0;
                                final accent = isUp
                                    ? AppColors.success(context)
                                    : AppColors.danger(context);

                                return InkWell(
                                  onTap: () {
                                    showMostTradedStockTooltip(
                                      context,
                                      item: item,
                                      logo: PrideLogo(
                                        symbol: item.symbol,
                                        size: 38,
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: AppColors.isDark(context)
                                              ? AppColors.border(context)
                                              : const Color(0xFFE5E7EB),
                                          width: 2,
                                        ),
                                      ),
                                    ),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 44,
                                          height: 44,
                                          child: Center(
                                            child: PrideLogo(
                                              symbol: item.symbol,
                                              size: 38,
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                item.symbol.isEmpty
                                                    ? "—"
                                                    : item.symbol,
                                                style: TextStyle(
                                                  fontSize: 15,
                                                  fontWeight: FontWeight.w800,
                                                  color: text,
                                                ),
                                              ),
                                              const SizedBox(height: 2),
                                              Text(
                                                item.companyName.isEmpty
                                                    ? "—"
                                                    : item.companyName,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w500,
                                                  color: muted,
                                                ),
                                              ),
                                              const SizedBox(height: 6),
                                              Text(
                                                "Vol: ${_formatCompact(item.volume)}   •   Turnover: ${_formatCompact(item.turnover)}",
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  fontWeight: FontWeight.w700,
                                                  color: muted,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              "₹${item.lastPrice.toStringAsFixed(2)}",
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: text,
                                              ),
                                            ),
                                            const SizedBox(height: 6),
                                            Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Container(
                                                  width: 18,
                                                  height: 18,
                                                  alignment: Alignment.center,
                                                  decoration: BoxDecoration(
                                                    color: accent,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          2,
                                                        ),
                                                  ),
                                                  child: Icon(
                                                    isUp
                                                        ? Icons
                                                              .arrow_outward_rounded
                                                        : Icons
                                                              .south_east_rounded,
                                                    size: 12,
                                                    color: Colors.white,
                                                  ),
                                                ),
                                                const SizedBox(width: 6),
                                                Text(
                                                  "${isUp ? "+" : ""}${item.changeAbs.toStringAsFixed(2)} (${isUp ? "+" : ""}${item.changePct.toStringAsFixed(2)}%)",
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    fontWeight: FontWeight.w900,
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
                        ],
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final String label;

  const _InfoChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFFFF4D9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border(context)),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w800,
          color: AppColors.text(context),
        ),
      ),
    );
  }
}

Future<Map<String, String>?> _openMostTradedFilterSheet(
  BuildContext context, {
  required String currentIndex,
  required String currentFilter,
}) async {
  const indexItems = ["ALL", "NIFTY50", "NIFTY100", "NIFTY500"];
  const filterItems = ["ALL", "GAINERS", "LOSERS"];

  String tempIndex = currentIndex;
  String tempFilter = currentFilter;
  final isDark = AppColors.isDark(context);

  return showModalBottomSheet<Map<String, String>>(
    context: context,
    isScrollControlled: true,
    backgroundColor: AppColors.card(context),
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
    ),
    builder: (ctx) {
      return StatefulBuilder(
        builder: (ctx, setModalState) {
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
                    "Select Filters",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w900,
                      color: AppColors.text(context),
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Index",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text(context),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: indexItems.map((e) {
                    final active = tempIndex == e;
                    return ChoiceChip(
                      label: Text(e),
                      selected: active,
                      onSelected: (_) => setModalState(() => tempIndex = e),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Filter Type",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text(context),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: filterItems.map((e) {
                    final active = tempFilter == e;
                    return ChoiceChip(
                      label: Text(e),
                      selected: active,
                      onSelected: (_) => setModalState(() => tempFilter = e),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(ctx, {
                        "index": tempIndex,
                        "filter": tempFilter,
                      });
                    },
                    child: const Text("Apply"),
                  ),
                ),
              ],
            ),
          );
        },
      );
    },
  );
}

class _CountRow extends StatelessWidget {
  final String label;
  final int count;

  const _CountRow({required this.label, required this.count});

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    return Row(
      children: [
        Text(
          label,
          style: TextStyle(fontWeight: FontWeight.w900, color: text),
        ),
        const SizedBox(width: 8),
        Text(
          "($count)",
          style: TextStyle(fontWeight: FontWeight.w800, color: muted),
        ),
      ],
    );
  }
}

class _EmptyBox extends StatelessWidget {
  final String title;
  final String subtitle;

  const _EmptyBox({required this.title, required this.subtitle});

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.isDark(context)
                ? const Color(0xFF1F1F1F)
                : const Color(0xFFF6F7F9),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(fontWeight: FontWeight.w900, color: text),
              ),
              const SizedBox(height: 4),
              Text(
                subtitle,
                style: TextStyle(fontWeight: FontWeight.w700, color: muted),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ErrorBox extends StatelessWidget {
  final String err;
  const _ErrorBox({required this.err});

  @override
  Widget build(BuildContext context) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      children: [
        Container(
          width: double.infinity,
          margin: const EdgeInsets.only(top: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.isDark(context)
                ? const Color(0xFF2A1616)
                : const Color(0xFFFFF1F1),
            border: Border.all(color: const Color(0xFFFCA5A5)),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            err,
            style: TextStyle(
              color: AppColors.isDark(context)
                  ? const Color(0xFFFCA5A5)
                  : const Color(0xFF991B1B),
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}

class _LoaderList extends StatelessWidget {
  const _LoaderList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      physics: const AlwaysScrollableScrollPhysics(
        parent: BouncingScrollPhysics(),
      ),
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
      itemCount: 8,
      separatorBuilder: (_, __) => const SizedBox(height: 0),
      itemBuilder: (_, __) {
        return Container(
          height: 78,
          margin: const EdgeInsets.only(bottom: 2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            color: AppColors.isDark(context)
                ? const Color(0xFF1F1F1F)
                : const Color(0xFFF6F7F9),
          ),
        );
      },
    );
  }
}
