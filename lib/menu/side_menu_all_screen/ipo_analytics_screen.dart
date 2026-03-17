import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/loader.dart';
import '../../services/user_service.dart';

class IpoAnalyticsScreen extends StatefulWidget {
  const IpoAnalyticsScreen({super.key});

  @override
  State<IpoAnalyticsScreen> createState() => _IpoAnalyticsScreenState();
}

class _IpoAnalyticsScreenState extends State<IpoAnalyticsScreen> {
  String tab = "current";
  String ipoStatus = "all";

  bool _loading = true;
  String _err = "";

  List<IpoApiItem> _all = [];

  // ✅ Pagination
  final ScrollController _scroll = ScrollController();
  bool _loadingMore = false;
  bool _hasMore = true;
  int _page = 1;
  final int _limit = 50;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
    _fetchIpos(reset: true);
  }

  @override
  void dispose() {
    _scroll.removeListener(_onScroll);
    _scroll.dispose();
    super.dispose();
  }

  String _sectionForTab(String t) {
    switch (t) {
      case "upcoming":
        return "upcoming";
      case "recent":
        return "listed";
      case "all":
        return "current";
      case "current":
      default:
        return "current";
    }
  }

  void _onScroll() {
    if (_loading || _loadingMore || !_hasMore) return;
    if (!_scroll.hasClients) return;

    final pos = _scroll.position;
    if (pos.pixels >= pos.maxScrollExtent - 180) {
      _fetchIpos(loadMore: true);
    }
  }

  Future<void> _fetchIpos({bool reset = false, bool loadMore = false}) async {
    try {
      if (reset) {
        setState(() {
          _loading = true;
          _err = "";
          _all = [];
          _page = 1;
          _hasMore = true;
          _loadingMore = false;
        });
      } else if (loadMore) {
        if (_loadingMore || !_hasMore) return;
        setState(() => _loadingMore = true);
      } else {
        setState(() {
          _loading = true;
          _err = "";
        });
      }

      final service = UserService();

      final int skip = (_page - 1) * _limit;

      final dynamic resp = await service.getLatestIpos(
        section: _sectionForTab(tab),
        skip: skip,
        limit: _limit,
      );

      final Map<String, dynamic> json = (resp is Map)
          ? Map<String, dynamic>.from(resp)
          : <String, dynamic>{};

      // debugPrint("📦 IPO section=${_sectionForTab(tab)} skip=$skip limit=$_limit");
      // debugPrint(const JsonEncoder.withIndent('  ').convert(json));

      List rawList = [];

      if (json["data"] is List) {
        rawList = List.from(json["data"]);
      } else if (json["data"] is Map) {
        final dataObj = Map<String, dynamic>.from(json["data"]);
        if (dataObj["data"] is List) {
          rawList = List.from(dataObj["data"]);
        } else if (dataObj["items"] is List) {
          rawList = List.from(dataObj["items"]);
        } else if (dataObj["results"] is List) {
          rawList = List.from(dataObj["results"]);
        }
      } else if (json["results"] is List) {
        rawList = List.from(json["results"]);
      }

      final items = rawList
          .whereType<Map>()
          .map((e) => IpoApiItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (!mounted) return;

      // ✅ If returned less than limit => no more pages
      final bool hasMoreNow = items.length >= _limit;

      setState(() {
        if (loadMore) {
          _all.addAll(items);
          _page += 1;
        } else {
          _all = items;
          _page = 2; // next page
        }

        _hasMore = hasMoreNow;
        _loading = false;
        _loadingMore = false;
        _err = "";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _err = e.toString();
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _openFilterSheet(BuildContext context) async {
    final result = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) {
        return _RightSideFilterSheet(
          brand: AppColors.primary,
          card: AppColors.card(context),
          text: AppColors.text(context),
          subText: AppColors.textMuted(context),
          initialSelected: ipoStatus,
        );
      },
    );

    if (result != null && mounted) {
      setState(() => ipoStatus = result);
    }
  }

  List<IpoApiItem> get _filtered {
    var list = _all;

    // SME tab filter (client side)
    if (tab == "sme") {
      list = list
          .where((x) => (x.typeRaw ?? "").toUpperCase().contains("SME"))
          .toList();
    }

    if (ipoStatus == "all") return list;

    if (ipoStatus == "open") {
      return list.where((x) => x.isLive == true).toList();
    }

    if (ipoStatus == "upcoming") {
      return list.where((x) => x.isLive == false).toList();
    }

    return list;
  }

  // Tabs
  static const List<_TabItem> tabs = [
    _TabItem(id: "current", label: "Current", icon: Icons.bolt),
    _TabItem(id: "upcoming", label: "Upcoming", icon: Icons.rocket_launch),
    _TabItem(id: "recent", label: "Recent Listings", icon: Icons.access_time),
    _TabItem(id: "sme", label: "SME IPOs", icon: Icons.work_outline),
    _TabItem(id: "all", label: "All", icon: Icons.grid_view),
  ];

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);

    final list = _filtered;

    return AppScaffold(
      title: "IPO Analytics",
      menuKey: "ipo",
      child: RefreshIndicator(
        onRefresh: () => _fetchIpos(reset: true),
        child: SingleChildScrollView(
          controller: _scroll,
          physics: const AlwaysScrollableScrollPhysics(
            parent: BouncingScrollPhysics(),
          ),
          child: Padding(
            // ✅ TOP GAP reduced (was 0, keep very small so it looks tight)
            padding: const EdgeInsets.fromLTRB(12, 6, 12, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ✅ Tabs (keep close to header by reducing below SizedBox)
                SizedBox(
                  height: 40,
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: const BouncingScrollPhysics(),
                    child: Row(
                      children: tabs.map((t) {
                        final active = tab == t.id;
                        return Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(20),
                            onTap: () {
                              setState(() => tab = t.id);
                              _fetchIpos(reset: true);
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: active ? brand : Colors.transparent,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                children: [
                                  Icon(
                                    t.icon,
                                    size: 14,
                                    color: active ? Colors.white : text,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    t.label,
                                    style: TextStyle(
                                      fontSize: 13.5,
                                      fontWeight: active
                                          ? FontWeight.w800
                                          : FontWeight.w600,
                                      color: active ? Colors.white : text,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                ),

                // ✅ gap reduced (was 12)
                const SizedBox(height: 8),

                // Title row + Filter
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "IPO Analytics",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: text,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => _openFilterSheet(context),
                      borderRadius: BorderRadius.circular(16),
                      child: SizedBox(
                        width: 32,
                        height: 32,
                        child: Center(
                          child: SvgPicture.asset(
                            AppAssets.SvgPicture,
                            width: 26,
                            height: 26,
                            colorFilter: ColorFilter.mode(
                              brand,
                              BlendMode.srcIn,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                if (_loading) ...[
                  const SkeletonCard(),
                  const SizedBox(height: 12),
                  const SkeletonCard(),
                  const SizedBox(height: 12),
                  const SkeletonCard(),
                ] else if (_err.isNotEmpty) ...[
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: card,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: const Color(0xFFFFEECC),
                        width: 1.5,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            "Error: $_err",
                            style: TextStyle(
                              color: text,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                        InkWell(
                          onTap: () => _fetchIpos(reset: true),
                          borderRadius: BorderRadius.circular(12),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: brand,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: const Text(
                              "Retry",
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  if (list.isEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 14),
                      child: Text(
                        "No IPOs found for filter: ${ipoStatus.toUpperCase()}",
                        style: TextStyle(
                          color: subText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),

                  ...list.map(
                    (it) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _IpoAccordionCard(
                        item: it,
                        brand: brand,
                        text: text,
                        subText: subText,
                        card: card,
                      ),
                    ),
                  ),

                  // ✅ Bottom pagination loader / end message
                  if (_loadingMore) ...[
                    const SizedBox(height: 10),
                    const Center(
                      child: SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ] else if (!_hasMore && list.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        "No more IPOs",
                        style: TextStyle(
                          color: subText,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 18),
                  ],
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// =====================================================
// API Model
// =====================================================

class IpoApiItem {
  static const String _STATIC_BASE = "https://api.pridecons.com/api/v1/static/";

  final String? section;
  final String? name;

  // logo object
  final String? logoAlt;
  final String? logoWidth;
  final String? logoHeight;
  final String? logoPath;

  final String? offerDateRaw;
  final String? typeRaw;
  final bool isLive;
  final String? statusText;

  final Map<String, String> cardFields;
  final List<IpoButton> buttons;
  final List<IpoPdf> pdfLinks;

  final String? url;
  final String? slug;

  const IpoApiItem({
    this.section,
    this.name,
    this.logoAlt,
    this.logoWidth,
    this.logoHeight,
    this.logoPath,
    this.offerDateRaw,
    this.typeRaw,
    required this.isLive,
    this.statusText,
    required this.cardFields,
    required this.buttons,
    required this.pdfLinks,
    this.url,
    this.slug,
  });

  factory IpoApiItem.fromJson(Map<String, dynamic> json) {
    final logo = (json["logo"] is Map)
        ? Map<String, dynamic>.from(json["logo"])
        : null;
    final detail = (json["detail"] is Map)
        ? Map<String, dynamic>.from(json["detail"])
        : null;

    final rawCard = (json["card_fields"] is Map)
        ? Map<String, dynamic>.from(json["card_fields"])
        : {};
    final cardFields = <String, String>{};
    rawCard.forEach((k, v) {
      if (k == null) return;
      final key = k.toString();
      final val = (v ?? "").toString();
      cardFields[key] = val;
    });

    final rawButtons = (json["buttons"] is List)
        ? List.from(json["buttons"])
        : const [];
    final buttons = rawButtons
        .whereType<Map>()
        .map((e) => IpoButton.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    final rawPdf = (detail?["pdf_links"] is List)
        ? List.from(detail?["pdf_links"])
        : const [];
    final pdfLinks = rawPdf
        .whereType<Map>()
        .map((e) => IpoPdf.fromJson(Map<String, dynamic>.from(e)))
        .toList();

    return IpoApiItem(
      section: json["section"]?.toString(),
      name: json["name"]?.toString(),
      logoAlt: logo?["alt"]?.toString(),
      logoWidth: logo?["width"]?.toString(),
      logoHeight: logo?["height"]?.toString(),
      logoPath: logo?["path"]?.toString(),
      offerDateRaw: json["offer_date_raw"]?.toString(),
      typeRaw: json["type_raw"]?.toString(),
      isLive: json["is_live"] == true,
      statusText: json["status_text"]?.toString(),
      cardFields: cardFields,
      buttons: buttons,
      pdfLinks: pdfLinks,
      url: json["url"]?.toString(),
      slug: json["slug"]?.toString(),
    );
  }

  String? get logoUrl {
    final p = logoPath;
    if (p == null || p.trim().isEmpty) return null;

    final s = p.trim();
    if (s.startsWith("http://") || s.startsWith("https://")) return s;

    return _STATIC_BASE + s.replaceFirst(RegExp(r'^/+'), '');
  }

  String? get documentUrl {
    if (pdfLinks.isNotEmpty &&
        (pdfLinks.first.href?.trim().isNotEmpty ?? false)) {
      return pdfLinks.first.href!.trim();
    }
    final b = buttons.firstWhere(
      (x) => (x.href ?? "").trim().isNotEmpty,
      orElse: () => const IpoButton(),
    );
    if ((b.href ?? "").trim().isNotEmpty) return b.href!.trim();
    if ((url ?? "").trim().isNotEmpty) return url!.trim();
    return null;
  }
}

class IpoButton {
  final String? label;
  final String? href;
  const IpoButton({this.label, this.href});

  factory IpoButton.fromJson(Map<String, dynamic> json) => IpoButton(
    label: json["label"]?.toString(),
    href: json["href"]?.toString(),
  );
}

class IpoPdf {
  final String? text;
  final String? href;
  const IpoPdf({this.text, this.href});

  factory IpoPdf.fromJson(Map<String, dynamic> json) =>
      IpoPdf(text: json["text"]?.toString(), href: json["href"]?.toString());
}

// =====================================================
// Tabs model
// =====================================================

class _TabItem {
  final String id;
  final String label;
  final IconData icon;
  const _TabItem({required this.id, required this.label, required this.icon});
}

// =====================================================
// Smart Logo
// =====================================================

class _SmartLogo extends StatelessWidget {
  final String? url;
  final double size;
  final BorderRadius radius;

  const _SmartLogo({
    required this.url,
    required this.size,
    required this.radius,
  });

  @override
  Widget build(BuildContext context) {
    final u = (url ?? "").trim();

    Widget placeholder() => Image.asset(
      AppAssets.corporateActions,
      width: size,
      height: size,
      fit: BoxFit.contain,
    );

    if (u.isEmpty) {
      return ClipRRect(borderRadius: radius, child: placeholder());
    }

    return ClipRRect(
      borderRadius: radius,
      child: Image.network(
        u,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => placeholder(),
      ),
    );
  }
}

// =====================================================
// Accordion Card
// =====================================================

class _IpoAccordionCard extends StatefulWidget {
  final IpoApiItem item;

  final Color brand;
  final Color text;
  final Color subText;
  final Color card;

  const _IpoAccordionCard({
    required this.item,
    required this.brand,
    required this.text,
    required this.subText,
    required this.card,
  });

  @override
  State<_IpoAccordionCard> createState() => _IpoAccordionCardState();
}

class _IpoAccordionCardState extends State<_IpoAccordionCard>
    with SingleTickerProviderStateMixin {
  bool open = false;

  Future<void> _openDoc(BuildContext context) async {
    final url = widget.item.documentUrl;
    if (url == null || url.trim().isEmpty) return;

    final uri = Uri.parse(url);
    final ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!ok && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Could not open document URL")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final it = widget.item;

    final badge = (it.statusText ?? (it.isLive ? "LIVE" : "IPO")).toUpperCase();
    final name = it.name ?? "IPO";

    final blocks = it.cardFields.entries
        .where((e) => e.key.trim().isNotEmpty && e.value.trim().isNotEmpty)
        .map((e) => _IpoBlock(k: e.key.toUpperCase(), v: e.value))
        .toList();

    final docUrl = it.documentUrl;
    final hasDoc = docUrl != null && docUrl.trim().isNotEmpty;

    return Container(
      decoration: BoxDecoration(
        color: widget.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFFFEECC), width: 2),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => setState(() => open = !open),
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Container(
                    width: 52,
                    height: 52,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(18),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: Center(
                      child: _SmartLogo(
                        url: it.logoUrl,
                        size: 46,
                        radius: BorderRadius.circular(18),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: widget.text,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            _BadgePill(
                              text: badge,
                              bg: widget.brand,
                              fg: Colors.white,
                            ),
                            if (it.typeRaw != null &&
                                it.typeRaw!.trim().isNotEmpty)
                              _BadgePill(
                                text: it.typeRaw!.trim(),
                                bg: widget.brand.withOpacity(0.10),
                                fg: widget.text,
                                border: widget.brand.withOpacity(0.25),
                              ),
                            if (it.offerDateRaw != null &&
                                it.offerDateRaw!.trim().isNotEmpty)
                              Text(
                                it.offerDateRaw!
                                    .replaceFirst("Offer Date:", "")
                                    .trim(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w700,
                                  color: widget.subText,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Icon(
                    open ? Icons.expand_less : Icons.expand_more,
                    color: widget.text.withOpacity(0.8),
                  ),
                ],
              ),
            ),
          ),
          ClipRect(
            child: AnimatedSize(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOut,
              child: open
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          if (blocks.isNotEmpty)
                            LayoutBuilder(
                              builder: (context, c) {
                                final w = c.maxWidth;
                                final pillW = (w * 0.48);

                                return Wrap(
                                  spacing: w * 0.04,
                                  runSpacing: 8,
                                  children: blocks.map((b) {
                                    return SizedBox(
                                      width: pillW,
                                      child: _InfoPill(
                                        k: b.k,
                                        v: b.v,
                                        border: widget.brand,
                                        keyColor: widget.subText,
                                        valColor: widget.text,
                                        bg: widget.card,
                                        shadowColor: const Color(0xFFFFEECC),
                                      ),
                                    );
                                  }).toList(),
                                );
                              },
                            ),
                          if (hasDoc) const SizedBox(height: 12),
                          if (hasDoc)
                            InkWell(
                              onTap: () => _openDoc(context),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                width: double.infinity,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                decoration: BoxDecoration(
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: widget.brand,
                                    width: 1.5,
                                  ),
                                ),
                                child: Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      AppIcons.featherFileText,
                                      size: 16,
                                      color: widget.text,
                                    ),
                                    const SizedBox(width: 8),
                                    Text(
                                      "View IPO Document",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                        color: widget.text,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                        ],
                      ),
                    )
                  : const SizedBox(height: 0, width: double.infinity),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgePill extends StatelessWidget {
  final String text;
  final Color bg;
  final Color fg;
  final Color? border;

  const _BadgePill({
    required this.text,
    required this.bg,
    required this.fg,
    this.border,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: border == null ? null : Border.all(color: border!, width: 1),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, color: fg),
      ),
    );
  }
}

class _IpoBlock {
  final String k;
  final String v;
  const _IpoBlock({required this.k, required this.v});
}

class _InfoPill extends StatelessWidget {
  final String k;
  final String v;
  final Color border;
  final Color keyColor;
  final Color valColor;
  final Color bg;
  final Color shadowColor;

  const _InfoPill({
    required this.k,
    required this.v,
    required this.border,
    required this.keyColor,
    required this.valColor,
    required this.bg,
    required this.shadowColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: border, width: 1),
        boxShadow: [
          BoxShadow(
            color: shadowColor.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        children: [
          Text(
            k,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: valColor,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            v,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: valColor,
            ),
          ),
        ],
      ),
    );
  }
}

// =====================================================
// Right Side Filter Modal
// =====================================================

class _RightSideFilterSheet extends StatefulWidget {
  final Color brand;
  final Color card;
  final Color text;
  final Color subText;

  final String initialSelected;

  const _RightSideFilterSheet({
    required this.brand,
    required this.card,
    required this.text,
    required this.subText,
    required this.initialSelected,
  });

  @override
  State<_RightSideFilterSheet> createState() => _RightSideFilterSheetState();
}

class _RightSideFilterSheetState extends State<_RightSideFilterSheet> {
  late String selected;

  @override
  void initState() {
    super.initState();
    selected = widget.initialSelected;
  }

  @override
  Widget build(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final w = MediaQuery.of(context).size.width;

    return SafeArea(
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(
          height: h,
          width: w * 0.78,
          decoration: BoxDecoration(
            color: widget.card,
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(18),
              bottomLeft: Radius.circular(18),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.15),
                blurRadius: 20,
                offset: const Offset(-6, 0),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 54, 14, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        "Filter",
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: widget.text,
                        ),
                      ),
                    ),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(10),
                      child: Padding(
                        padding: const EdgeInsets.all(6),
                        child: Icon(Icons.close, size: 20, color: widget.text),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  "IPO Status",
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    color: widget.subText,
                  ),
                ),
                const SizedBox(height: 10),
                _FilterOptionTile(
                  title: "All",
                  selected: selected == "all",
                  brand: widget.brand,
                  text: widget.text,
                  onTap: () => setState(() => selected = "all"),
                ),
                const SizedBox(height: 10),
                _FilterOptionTile(
                  title: "Upcoming",
                  selected: selected == "upcoming",
                  brand: widget.brand,
                  text: widget.text,
                  onTap: () => setState(() => selected = "upcoming"),
                ),
                const SizedBox(height: 10),
                _FilterOptionTile(
                  title: "Open",
                  selected: selected == "open",
                  brand: widget.brand,
                  text: widget.text,
                  onTap: () => setState(() => selected = "open"),
                ),
                const Spacer(),
                InkWell(
                  onTap: () => Navigator.pop(context, selected),
                  borderRadius: BorderRadius.circular(14),
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: widget.brand,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Center(
                      child: Text(
                        "Done",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FilterOptionTile extends StatelessWidget {
  final String title;
  final bool selected;
  final Color brand;
  final Color text;
  final VoidCallback onTap;

  const _FilterOptionTile({
    required this.title,
    required this.selected,
    required this.brand,
    required this.text,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: selected ? brand : const Color(0xFFFFEECC),
            width: 1.5,
          ),
          color: selected ? brand.withOpacity(0.08) : Colors.transparent,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: text,
                ),
              ),
            ),
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? brand : text.withOpacity(0.35),
                  width: 1.5,
                ),
              ),
              child: selected
                  ? Center(
                      child: Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: brand,
                        ),
                      ),
                    )
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}

// =====================================================
// ✅ MINI / INLINE IPO LIST (for MarketsHome)
// =====================================================

class IpoAnalyticsMini extends StatefulWidget {
  final int limit;
  final String section;
  final bool showTitle;

  const IpoAnalyticsMini({
    super.key,
    this.limit = 5,
    this.section = "upcoming",
    this.showTitle = false,
  });

  @override
  State<IpoAnalyticsMini> createState() => _IpoAnalyticsMiniState();
}

class _IpoAnalyticsMiniState extends State<IpoAnalyticsMini> {
  bool _loading = true;
  String _err = "";
  List<IpoApiItem> _items = [];

  @override
  void initState() {
    super.initState();
    _fetch();
  }

  Future<void> _fetch() async {
    try {
      setState(() {
        _loading = true;
        _err = "";
      });

      final service = UserService();

      // ✅ API only supports section
      final dynamic resp = await service.getLatestIpos(section: widget.section);

      final Map<String, dynamic> json = (resp is Map)
          ? Map<String, dynamic>.from(resp)
          : <String, dynamic>{};

      debugPrint("📦 IPO MINI section=${widget.section}");
      debugPrint(const JsonEncoder.withIndent('  ').convert(json));

      List rawList = [];

      // ✅ extract list from many possible shapes
      if (json["data"] is List) {
        rawList = List.from(json["data"]);
      } else if (json["data"] is Map) {
        final dataObj = Map<String, dynamic>.from(json["data"]);
        if (dataObj["data"] is List) {
          rawList = List.from(dataObj["data"]);
        } else if (dataObj["items"] is List) {
          rawList = List.from(dataObj["items"]);
        } else if (dataObj["results"] is List) {
          rawList = List.from(dataObj["results"]);
        }
      } else if (json["results"] is List) {
        rawList = List.from(json["results"]);
      }

      final items = rawList
          .whereType<Map>()
          .map((e) => IpoApiItem.fromJson(Map<String, dynamic>.from(e)))
          .toList();

      if (!mounted) return;

      setState(() {
        _items = items.take(widget.limit).toList();
        _loading = false;
        _err = "";
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _err = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);

    if (_loading) {
      return Column(
        children: const [
          SkeletonCard(),
          SizedBox(height: 12),
          SkeletonCard(),
          SizedBox(height: 12),
          SkeletonCard(),
        ],
      );
    }

    if (_err.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: const Color(0xFFFFEECC), width: 1.5),
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                "Error: $_err",
                style: TextStyle(color: text, fontWeight: FontWeight.w700),
              ),
            ),
            InkWell(
              onTap: _fetch,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: brand,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  "Retry",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ),
      );
    }

    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          "No IPOs found",
          style: TextStyle(color: subText, fontWeight: FontWeight.w700),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.showTitle) ...[
          Text(
            "IPO (Top ${widget.limit})",
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: text,
            ),
          ),
          const SizedBox(height: 10),
        ],
        ..._items.map(
          (it) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _IpoAccordionCard(
              item: it,
              brand: brand,
              text: text,
              subText: subText,
              card: card,
            ),
          ),
        ),
      ],
    );
  }
}
