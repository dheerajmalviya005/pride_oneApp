import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart'; // ✅ AppColors
import '../../../widgets/app_scaffold.dart';
import './PremiumPlanSheetModel/PremiumPlanSheet.dart';

/* ===============================
   MODELS
================================ */
class PlanItem {
  final String id;
  final String title;
  final String badge;
  final int price;

  /// ✅ optional: agar API se calls aate hain to use karo,
  /// warna price ke basis par auto-calc ho jayega
  final int? includedCalls;

  final List<String> services;
  final String description;
  final String tierKey;
  final IconData icon;

  const PlanItem({required this.id, required this.title, required this.badge, required this.price, this.includedCalls, required this.services, required this.description, required this.tierKey, required this.icon});
}

class PlanGridScreen extends StatefulWidget {
  const PlanGridScreen({super.key});

  @override
  State<PlanGridScreen> createState() => _PlanGridScreenState();
}

class _PlanGridScreenState extends State<PlanGridScreen> {
  static const List<Map<String, String>> _categories = [
    {"key": "all", "label": "ALL"},
    {"key": "basic", "label": "BASIC"},
    {"key": "premium", "label": "PREMIUM"},
    {"key": "ultra", "label": "ULTRA\nPREMIUM"},
    {"key": "mega", "label": "MEGA"},
  ];

  /// ✅ demo data (API se replace kar dena)
  static const List<PlanItem> _data = [
    PlanItem(
      id: "p1",
      title: "Premium Combo Option Service",
      badge: "Professional",
      price: 149999,
      includedCalls: 125, // ✅ provided by API (fixed)
      services: ["Stock Option", "Index Option"],
      description: "Premium Combo Option Service (PREMIUM) — Up to 125 calls (CALL). Includes: Stock Option Call Buy, Stock Option Put Buy, Index Option...",
      tierKey: "premium",
      icon: Icons.emoji_events_outlined,
    ),
    PlanItem(
      id: "p2",
      title: "Ultra Premium Stock Option",
      badge: "Enterprise",
      price: 74999,
      includedCalls: 50,
      services: ["Stock Option"],
      description: "Ultra Premium Stock Option (ULTRA PREMIUM) — Up to 50 calls (CALL). Includes: Stock Option Call Buy, Stock Option Put Buy. Service ends...",
      tierKey: "ultra",
      icon: Icons.rocket_launch_outlined,
    ),

    // ✅ yaha includedCalls null hai => price se auto-calc hoga
    PlanItem(
      id: "p3",
      title: "Premium Cash",
      badge: "Professional",
      price: 24999,
      includedCalls: null,
      services: ["Equity Cash"],
      description: "Premium Cash (PREMIUM) — Calls auto-calculated from price. Includes: Equity Cash Buy, Equity Cash Sell. Service ends once calls completed...",
      tierKey: "premium",
      icon: Icons.emoji_events_outlined,
    ),
    PlanItem(
      id: "p4",
      title: "Ultra Premium Cash",
      badge: "Enterprise",
      price: 74999,
      includedCalls: null,
      services: ["Equity Cash"],
      description: "Ultra Premium Cash (ULTRA PREMIUM) — Calls auto-calculated from price. Includes: Equity Cash Buy, Equity Cash Sell. Service ends once...",
      tierKey: "ultra",
      icon: Icons.rocket_launch_outlined,
    ),
  ];

  String tab = "all";

  List<PlanItem> get filtered {
    if (tab == "all") return _data;
    return _data.where((p) => p.tierKey == tab).toList();
  }

  /// ✅ RULE: price change => calls update
  /// yaha formula apne business logic ke hisab se set kar lo
  int _calcCallsFromPrice(int price) {
    // Example mapping (edit freely):
    // <= 25k => 85
    // <= 75k => 50
    // <= 1.5L => 125
    if (price <= 25000) return 85;
    if (price <= 75000) return 50;
    if (price <= 150000) return 125;

    // fallback: every 1000 => +1 call (example)
    final base = 125;
    final extra = ((price - 150000) / 1000).floor();
    return base + extra;
  }

  int _callsFor(PlanItem item) => item.includedCalls ?? _calcCallsFromPrice(item.price);

  String _formatINR(int n) {
    final s = n.toString();
    if (s.length <= 3) return s;
    final last3 = s.substring(s.length - 3);
    final rest = s.substring(0, s.length - 3);
    final buf = StringBuffer();
    for (int i = 0; i < rest.length; i++) {
      final idxFromEnd = rest.length - i;
      buf.write(rest[i]);
      if (idxFromEnd > 1 && idxFromEnd % 2 == 1) buf.write(",");
    }
    return "${buf.toString()},$last3";
  }

  Future<void> _openPlanSheet(PlanItem item) async {
    final calls = _callsFor(item);

    final tags = <String>[item.badge.toUpperCase(), ...item.services.map((s) => s.toUpperCase())];

    final specs = <SheetSpec>[SheetSpec(label: "INCLUDED CALLS", value: "$calls"), SheetSpec(label: "PRICE", value: "₹ ${_formatINR(item.price)}"), SheetSpec(label: "PLAN", value: item.title)];

    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.45),
      isScrollControlled: true,
      useSafeArea: false, // ✅ bottom 0
      builder: (_) => PremiumPlanSheet(title: item.title, tags: tags, specs: specs, buyText: "Buy", onBuy: () => Navigator.pop(context)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);

    return AppScaffold(
      title: "Plans",
      menuKey: "plans",
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light),
        child: SafeArea(
          top: false,
          child: Column(
            children: [
              const SizedBox(height: 14),
              _TabsWrap(tab: tab, onChange: (k) => setState(() => tab = k)),
              const SizedBox(height: 14),

              Expanded(
                child: ListView.separated(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 24),
                  itemCount: filtered.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 14),
                  itemBuilder: (context, i) {
                    final item = filtered[i];
                    return _PlanCardRow(item: item, calls: _callsFor(item), brand: AppColors.primary, text: text, subText: subText, card: card, border: border, formatINR: _formatINR, onGetStarted: () => _openPlanSheet(item));
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ===============================
   TABS (AppColors based)
================================ */
class _TabsWrap extends StatelessWidget {
  final String tab;
  final ValueChanged<String> onChange;

  const _TabsWrap({required this.tab, required this.onChange});

  static const List<Map<String, String>> _cats = [
    {"key": "all", "label": "ALL"},
    {"key": "basic", "label": "BASIC"},
    {"key": "premium", "label": "PREMIUM"},
    {"key": "ultra", "label": "ULTRA\nPREMIUM"},
    {"key": "mega", "label": "MEGA"},
  ];

  @override
  Widget build(BuildContext context) {
    final brand = AppColors.primary;
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);

    return Container(
      padding: const EdgeInsets.all(6),
      margin: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.lightSurfaceWarm, width: 1),
        color: AppColors.card(context),
      ),
      child: Row(
        children: [
          for (final c in _cats)
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 3),
                child: InkWell(
                  onTap: () => onChange(c["key"]!),
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      color: tab == c["key"] ? AppColors.lightSurfaceWarm : AppColors.card(context),
                      borderRadius: BorderRadius.circular(12),
                      border: tab == c["key"] ? Border.all(color: brand, width: 1) : null,
                    ),
                    child: Text(
                      c["label"]!,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11.5, height: 1.2, fontWeight: FontWeight.w800, color: tab == c["key"] ? text : subText),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/* ===============================
   ROW CARD (AppColors + no overflow)
================================ */
class _PlanCardRow extends StatefulWidget {
  final PlanItem item;
  final int calls;

  final Color brand;
  final Color text;
  final Color subText;
  final Color card;
  final Color border;

  final String Function(int) formatINR;
  final VoidCallback onGetStarted;

  const _PlanCardRow({required this.item, required this.calls, required this.brand, required this.text, required this.subText, required this.card, required this.border, required this.formatINR, required this.onGetStarted});

  @override
  State<_PlanCardRow> createState() => _PlanCardRowState();
}

class _PlanCardRowState extends State<_PlanCardRow> {
  bool expanded = false;

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    final success = AppColors.success(context);
    final successSoft = AppColors.isDark(context) ? const Color(0xFF0F1A12) : AppColors.lightSuccessSoft;

    final softBlue = AppColors.isDark(context) ? const Color(0xFF0F172A) : const Color(0xFFF2F7FF);
    final softBlueBorder = AppColors.isDark(context) ? const Color(0xFF1F2A44) : const Color(0xFFCAE2FF);
    final iconColor = AppColors.isDark(context) ? const Color(0xFF7AA7FF) : const Color(0xFF1677FF);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: widget.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: widget.border.withOpacity(0.7), width: 1),
        boxShadow: [if (!AppColors.isDark(context)) BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 14, offset: const Offset(0, 10))],
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: softBlue,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: softBlueBorder, width: 1),
                ),
                child: Icon(item.icon, color: iconColor, size: 24),
              ),
              const SizedBox(width: 10),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: widget.text, height: 1.15),
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.isDark(context) ? const Color(0xFF1C232E) : AppColors.lightSurfaceWarm,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(color: widget.brand.withOpacity(0.35), width: 1),
                      ),
                      child: Text(
                        item.badge,
                        style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w900, color: widget.text),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(
                  color: AppColors.isDark(context) ? const Color(0xFF1A1A1A) : const Color(0xFFF7F7F7),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: widget.border.withOpacity(0.8), width: 1),
                ),
                child: Text(
                  "₹${widget.formatINR(item.price)}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: widget.text),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: softBlue,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: softBlueBorder, width: 1),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    "Included Calls",
                    style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: widget.text),
                  ),
                ),
                Text(
                  "${widget.calls}",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: iconColor),
                ),
              ],
            ),
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              "Included Services",
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: widget.text),
            ),
          ),
          const SizedBox(height: 8),

          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: [
              for (final s in item.services)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                  decoration: BoxDecoration(
                    color: successSoft,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: success.withOpacity(0.35), width: 1),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: success, size: 16),
                      const SizedBox(width: 6),
                      Text(
                        s,
                        style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: widget.text),
                      ),
                    ],
                  ),
                ),
            ],
          ),

          const SizedBox(height: 10),

          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              item.description,
              maxLines: expanded ? 8 : 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600, color: widget.subText, height: 1.35),
            ),
          ),
          const SizedBox(height: 6),

          Align(
            alignment: Alignment.centerLeft,
            child: InkWell(
              onTap: () => setState(() => expanded = !expanded),
              child: Text(
                expanded ? "Show less" : "Show more",
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w900, color: iconColor),
              ),
            ),
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: widget.onGetStarted,
              style: ElevatedButton.styleFrom(
                backgroundColor: widget.brand,
                elevation: 0,
                padding: const EdgeInsets.symmetric(vertical: 13),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Text(
                    "Get Started",
                    style: TextStyle(fontSize: 14.5, fontWeight: FontWeight.w900, color: Colors.white),
                  ),
                  SizedBox(width: 10),
                  Icon(Icons.arrow_forward, color: Colors.white, size: 18),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
