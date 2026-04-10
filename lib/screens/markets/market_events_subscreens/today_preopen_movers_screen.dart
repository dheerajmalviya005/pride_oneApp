import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/assets.dart';
import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../services/user_service.dart';
import '../../markets/market_events_subscreens/top_gainers_losers_screen.dart'
    show PreopenMoverItem;
import '../../markets/market_events_subscreens/top_gainers_losers_subscreens/stock_tooltip.dart';

/* ================================
  LOGO URL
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
  SCREEN
================================ */

class TodayPreopenMoversScreen extends StatefulWidget {
  const TodayPreopenMoversScreen({super.key});

  @override
  State<TodayPreopenMoversScreen> createState() =>
      _TodayPreopenMoversScreenState();
}

class _TodayPreopenMoversScreenState extends State<TodayPreopenMoversScreen> {
  final _svc = UserService();

  String selectedTab = "gainers"; // gainers | losers
  String selectedIndex = "NIFTY50";

  bool _loading = true;
  String _err = "";

  List<PreopenMoverItem> _gainers = [];
  List<PreopenMoverItem> _losers = [];

  String _latestTradeDate = "";
  int _gainersCount = 0;
  int _losersCount = 0;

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

      final res = await _svc.getTodayPreopenMovers(
        index: selectedIndex,
        filterType: "ALL", // backend if ignored, still okay
        limit: 3,
      );

      _latestTradeDate = (res["trade_date"] ?? "").toString();

      _gainersCount = (res["gainers_count"] is num)
          ? (res["gainers_count"] as num).toInt()
          : int.tryParse((res["gainers_count"] ?? "0").toString()) ?? 0;

      _losersCount = (res["losers_count"] is num)
          ? (res["losers_count"] as num).toInt()
          : int.tryParse((res["losers_count"] ?? "0").toString()) ?? 0;

      final gainersRaw = _asList(res["gainers"]);
      final losersRaw = _asList(res["losers"]);

      final gainers = gainersRaw
          .whereType<Map>()
          .map((m) => PreopenMoverItem.fromJson(Map<String, dynamic>.from(m)))
          .toList();

      final losers = losersRaw
          .whereType<Map>()
          .map((m) => PreopenMoverItem.fromJson(Map<String, dynamic>.from(m)))
          .toList();

      setState(() {
        _gainers = gainers;
        _losers = losers;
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

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final border = AppColors.border(context);
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);

    final pillBg = AppColors.isDark(context)
        ? const Color(0xFF1B1B1B)
        : const Color(0xFFFFF4D9);

    final list = selectedTab == "gainers" ? _gainers : _losers;
    final count = selectedTab == "gainers" ? _gainersCount : _losersCount;

    return AppScaffold(
      title: "Today's Preopen/Movers",
      menuKey: "today_preopen_movers",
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
                          "Today's Preopen/Movers",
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
                      final v = await _openPreopenIndexSheet(
                        context,
                        selectedIndex,
                      );
                      if (v != null && v != selectedIndex) {
                        setState(() => selectedIndex = v);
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
              const SizedBox(height: 10),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: pillBg,
                  borderRadius: BorderRadius.circular(25),
                  border: Border.all(color: border, width: 1),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _PillTab(
                        label: "Top Gainers",
                        active: selectedTab == "gainers",
                        brand: brand,
                        muted: muted,
                        onTap: () => setState(() => selectedTab = "gainers"),
                      ),
                    ),
                    Expanded(
                      child: _PillTab(
                        label: "Top Losers",
                        active: selectedTab == "losers",
                        brand: brand,
                        muted: muted,
                        onTap: () => setState(() => selectedTab = "losers"),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: _loading
                    ? const _LoaderList()
                    : _err.isNotEmpty
                    ? _ErrorBox(err: _err)
                    : list.isEmpty
                    ? _EmptyBox(
                        title: "No data found",
                        subtitle: "Index: $selectedIndex",
                      )
                    : Column(
                        children: [
                          _CountRow(
                            label: selectedTab == "gainers"
                                ? "Gainers"
                                : "Losers",
                            count: count,
                          ),
                          const SizedBox(height: 6),
                          Expanded(
                            child: ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
                              itemCount: list.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 0),
                              itemBuilder: (_, i) {
                                return _StockRow(
                                  item: list[i],
                                  border: AppColors.isDark(context)
                                      ? AppColors.border(context)
                                      : const Color(0xFFE5E7EB),
                                  text: AppColors.text(context),
                                  sub: AppColors.textMuted(context),
                                  logo: PrideLogo(
                                    symbol: list[i].symbol,
                                    size: 38,
                                  ),
                                  onTap: () {
                                    showPreopenStockTooltip(
                                      context,
                                      item: list[i],
                                      logo: PrideLogo(
                                        symbol: list[i].symbol,
                                        size: 38,
                                      ),
                                    );
                                  },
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

class _StockRow extends StatelessWidget {
  final PreopenMoverItem item;
  final Color border;
  final Color text;
  final Color sub;
  final Widget logo;
  final VoidCallback onTap;

  const _StockRow({
    required this.item,
    required this.border,
    required this.text,
    required this.sub,
    required this.logo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isUp = item.changePct >= 0;
    final accent = isUp
        ? AppColors.success(context)
        : AppColors.danger(context);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: border, width: 2)),
        ),
        child: Row(
          children: [
            SizedBox(width: 44, height: 44, child: Center(child: logo)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.symbol.isEmpty ? "—" : item.symbol,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w800,
                      color: text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item.companyName.isEmpty ? "—" : item.companyName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: sub,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "₹${item.preopenPrice.toStringAsFixed(2)}",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: text,
                  ),
                ),
                const SizedBox(height: 6),
                _MoveLine(
                  isUp: isUp,
                  points: item.changeAbs,
                  pct: item.changePct,
                  accent: accent,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _MoveLine extends StatelessWidget {
  final bool isUp;
  final double points;
  final double pct;
  final Color accent;

  const _MoveLine({
    required this.isUp,
    required this.points,
    required this.pct,
    required this.accent,
  });

  @override
  Widget build(BuildContext context) {
    final pTxt = "${isUp ? "+" : ""}${points.toStringAsFixed(2)}";
    final pctTxt = "${isUp ? "+" : ""}${pct.toStringAsFixed(2)}%";

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 18,
          height: 18,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: accent,
            borderRadius: BorderRadius.circular(2),
          ),
          child: Icon(
            isUp ? Icons.arrow_outward_rounded : Icons.south_east_rounded,
            size: 12,
            color: Colors.white,
          ),
        ),
        const SizedBox(width: 6),
        Text(
          "$pTxt ($pctTxt)",
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w900,
            color: accent,
          ),
        ),
      ],
    );
  }
}

class _PillTab extends StatelessWidget {
  final String label;
  final bool active;
  final Color brand;
  final Color muted;
  final VoidCallback onTap;

  const _PillTab({
    required this.label,
    required this.active,
    required this.brand,
    required this.muted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: active ? brand : Colors.transparent,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 16.66,
            fontWeight: FontWeight.w700,
            color: active ? AppColors.white : muted,
          ),
        ),
      ),
    );
  }
}

Future<String?> _openPreopenIndexSheet(
  BuildContext context,
  String current,
) async {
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
                    color: active ? AppColors.primary : AppColors.text(context),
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
          height: 68,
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
