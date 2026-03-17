import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../core/constants/assets.dart';
import '../../../core/constants/colors.dart';
import '../../../widgets/app_scaffold.dart';
import '../../../services/user_service.dart';

// ✅ your sub screens
import 'top_gainers_losers_subscreens/top_gainers.dart';
import 'top_gainers_losers_subscreens/top_losers.dart';

/* ================================
  LOGO URL (single place)
================================ */
const String LOGO_BASE_URL = "https://api.pridecons.com/api/v1/static/logo/";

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
  API MODEL (preopen movers item)
================================ */

class PreopenMoverItem {
  final int tokenId;
  final String symbol;
  final String series;
  final String companyName;

  final double preopenPrice;
  final double prevClose;
  final double changeAbs; // ✅ points
  final double changePct; // ✅ already in percent units (0.40 means 0.40%)
  final DateTime? preopenTime;

  PreopenMoverItem({
    required this.tokenId,
    required this.symbol,
    required this.series,
    required this.companyName,
    required this.preopenPrice,
    required this.prevClose,
    required this.changeAbs,
    required this.changePct,
    required this.preopenTime,
  });

  static double _toD(dynamic v) {
    final n = (v is num) ? v.toDouble() : double.tryParse(v?.toString() ?? "");
    return (n == null || !n.isFinite) ? 0.0 : 0.0 + n;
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

  factory PreopenMoverItem.fromJson(Map<String, dynamic> j) {
    final prevClose = _toD(j["prev_close"]);
    final lastPrice = _toD(j["last_price"]);
    final changePct = _toD(j["change_pct"]);
    final changeAbs = lastPrice - prevClose;

    return PreopenMoverItem(
      tokenId: _toI(j["token_id"]),
      symbol: (j["symbol"] ?? "").toString().trim(),
      series: (j["series"] ?? "").toString(),
      companyName: (j["company_name"] ?? "").toString(),
      preopenPrice: lastPrice,
      prevClose: prevClose,
      changeAbs: changeAbs,
      changePct: changePct,
      preopenTime: _toDt(j["interval_start"]),
    );
  }
}

/* ================================
  SCREEN
================================ */

class TopGainersLosersScreen extends StatefulWidget {
  const TopGainersLosersScreen({super.key});

  @override
  State<TopGainersLosersScreen> createState() => _TopGainersLosersScreenState();
}

class _TopGainersLosersScreenState extends State<TopGainersLosersScreen> {
  final _svc = UserService();

  String selectedTab = "gainers"; // gainers | losers
  String selectedIndex = "NIFTY50"; // NIFTY50 / NIFTY100 / NIFTY500

  bool _loading = true;
  String _err = "";

  // ✅ API already gives separate arrays
  List<PreopenMoverItem> _gainers = [];
  List<PreopenMoverItem> _losers = [];

  // meta
  String _latestTradeDate = "";
  int _gainersCount = 0;
  int _losersCount = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _log(String msg) {
    print("[PreopenMovers] $msg");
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

      final gainersRes = await _svc.getPreopenMovers(
        index: selectedIndex,
        filterType: "GAINERS",
        limit: 50,
      );

      final losersRes = await _svc.getPreopenMovers(
        index: selectedIndex,
        filterType: "LOSERS",
        limit: 50,
      );

      _latestTradeDate =
          (gainersRes["latest_trade_date"] ??
                  losersRes["latest_trade_date"] ??
                  "")
              .toString();

      _gainersCount = (gainersRes["count"] is num)
          ? (gainersRes["count"] as num).toInt()
          : int.tryParse((gainersRes["count"] ?? "0").toString()) ?? 0;

      _losersCount = (losersRes["count"] is num)
          ? (losersRes["count"] as num).toInt()
          : int.tryParse((losersRes["count"] ?? "0").toString()) ?? 0;

      final gainersRaw = _asList(gainersRes["data"]);
      final losersRaw = _asList(losersRes["data"]);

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

      _log(
        "index=$selectedIndex gainers=${gainers.length} losers=${losers.length}",
      );
    } catch (e) {
      _log("ERROR: $e");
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
      title: "Top Gainers/Losers",
      menuKey: "top_gainers_losers",
      child: RefreshIndicator(
        onRefresh: _load,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
          child: Column(
            children: [
              // ====== header row ======
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Top Gainers/Losers",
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
                      final v = await _openIndexSheet(context, selectedIndex);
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

              // ====== pill tabs ======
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

              // ====== content ======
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
                            child: selectedTab == "gainers"
                                ? TopGainers(
                                    items: list,
                                    logoBuilder: (sym) =>
                                        PrideLogo(symbol: sym, size: 38),
                                  )
                                : TopLosers(
                                    items: list,
                                    logoBuilder: (sym) =>
                                        PrideLogo(symbol: sym, size: 38),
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

/* ================================
  Bottom Sheet: Index select
================================ */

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

/* ================================
  UI helpers
================================ */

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
