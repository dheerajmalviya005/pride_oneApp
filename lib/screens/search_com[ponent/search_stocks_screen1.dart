import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/assets.dart';

class SearchScreen2 extends StatefulWidget {
  final String prefill;
  const SearchScreen2({super.key, this.prefill = ""});

  @override
  State<SearchScreen2> createState() => _SearchScreen2State();
}

/* ===============================
   RN DATA (same)
================================ */
class _StockItem {
  final String id;
  final String title;
  final String subtitle;
  final double price;
  final double change;
  final String segment; // Options/Equity/Futures

  const _StockItem({required this.id, required this.title, required this.subtitle, required this.price, required this.change, required this.segment});
}

class _SearchScreen2State extends State<SearchScreen2> {
  static const List<String> _tabs = ["All", "Equity", "Futures", "Options"];
  String activeTab = "All";

  late final TextEditingController _queryCtrl;

  // RN SAMPLE
  final List<_StockItem> _sample = List.generate(12, (i) {
    final idx = i + 1;
    final seg = (i % 3 == 0)
        ? "Options"
        : (i % 2 == 0)
        ? "Equity"
        : "Futures";
    return _StockItem(id: "$idx", title: "Wipro", subtitle: "Wipro", price: 910.89, change: 17.8, segment: seg);
  });

  @override
  void initState() {
    super.initState();
    _queryCtrl = TextEditingController(text: widget.prefill);
  }

  @override
  void dispose() {
    _queryCtrl.dispose();
    super.dispose();
  }

  String get query => _queryCtrl.text;

  List<_StockItem> get filtered {
    final byTab = (activeTab == "All") ? _sample : _sample.where((x) => x.segment == activeTab).toList();

    final q = query.trim().toLowerCase();
    if (q.isEmpty) return byTab;

    return byTab.where((x) => x.title.toLowerCase().contains(q) || x.subtitle.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final border = AppColors.border(context);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light),
      child: Scaffold(
        backgroundColor: AppColors.card(context),
        extendBody: true,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Column(
              children: [
                const SizedBox(height: 18),

                // ======================
                // Search Row
                // ======================
                Row(
                  children: [
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      borderRadius: BorderRadius.circular(18),
                      child: const SizedBox(
                        width: 36,
                        height: 36,
                        child: Center(child: Icon(Icons.close, size: 35, color: Colors.black)),
                      ),
                    ),
                    const SizedBox(width: 8),

                    Expanded(
                      child: Container(
                        height: 44,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                        decoration: BoxDecoration(
                          color: AppColors.card(context),
                          borderRadius: BorderRadius.circular(40),
                          border: Border.all(color: const Color(0xFFFFD78A), width: 2),
                        ),
                        child: Row(
                          children: [
                            Container(
                              width: 34,
                              height: 34,
                              decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(18)),
                              child: const Icon(Icons.search, size: 18, color: Colors.white),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextField(
                                controller: _queryCtrl,
                                onChanged: (_) => setState(() {}),
                                textInputAction: TextInputAction.search,
                                decoration: const InputDecoration(
                                  hintText: "Search stocks",
                                  hintStyle: TextStyle(color: Color(0xFF999999)),
                                  border: InputBorder.none,
                                  isDense: true,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: text),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // ======================
                // Tabs Row
                // ======================
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: _tabs.map((t) {
                    final active = t == activeTab;
                    return InkWell(
                      onTap: () => setState(() => activeTab = t),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 14),
                        decoration: BoxDecoration(color: active ? AppColors.primary : Colors.transparent, borderRadius: BorderRadius.circular(16)),
                        child: Text(
                          t,
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: active ? Colors.white : text),
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 10),

                // ======================
                // List
                // ======================
                Expanded(
                  child: ListView.separated(
                    physics: const BouncingScrollPhysics(),
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => Container(height: 1, color: border.withOpacity(0.7)),
                    itemBuilder: (_, i) {
                      final item = filtered[i];
                      final isUp = item.change >= 0;
                      final changeColor = isUp ? const Color(0xFF21BF73) : AppColors.lightDanger;
                      final changeBg = isUp ? const Color(0xFF5EAE8A) : const Color(0xFFFF0008);

                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                        color: AppColors.card(context),
                        child: Row(
                          children: [
                            // logo
                            SizedBox(
                              width: 54,
                              height: 50,
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.asset(AppAssets.teslaLogo, fit: BoxFit.cover),
                              ),
                            ),

                            const SizedBox(width: 10),

                            // meta
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: TextStyle(color: text, fontSize: 15, fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    item.subtitle,
                                    style: const TextStyle(color: Color(0xFFAAAAAA), fontSize: 15, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ),

                            // right block
                            SizedBox(
                              width: 110,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    "\$${item.price.toStringAsFixed(2)}",
                                    style: TextStyle(color: text, fontSize: 16, fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Container(
                                        width: 18,
                                        height: 18,
                                        margin: const EdgeInsets.only(right: 6),
                                        decoration: BoxDecoration(color: changeBg, borderRadius: BorderRadius.circular(4)),
                                        child: Icon(isUp ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: Colors.white),
                                      ),
                                      Text(
                                        "${isUp ? "+" : "-"}${item.change.abs().toStringAsFixed(1)}",
                                        style: TextStyle(color: changeColor, fontSize: 12, fontWeight: FontWeight.w800),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      );
                    },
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
