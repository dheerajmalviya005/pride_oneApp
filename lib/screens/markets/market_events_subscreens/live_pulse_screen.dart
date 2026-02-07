import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/constants/colors.dart'; // AppColors
import '../../../core/constants/assets.dart'; // AppAssets
import '../../../widgets/app_scaffold.dart';
import '../../../app/routes.dart';

class LivePulseScreen extends StatefulWidget {
  const LivePulseScreen({super.key});

  @override
  State<LivePulseScreen> createState() => _LivePulseScreenState();
}

class _StockRowItem {
  final String id;
  final String symbol;
  final String datetime;
  final double price;
  final double change;
  final int changePct;
  final String logoAsset;
  final List<double> spark;

  const _StockRowItem({required this.id, required this.symbol, required this.datetime, required this.price, required this.change, required this.changePct, required this.logoAsset, required this.spark});
}

class _LivePulseScreenState extends State<LivePulseScreen> {
  final _rng = Random();

  List<double> _makeSpark() {
    return List.generate(30, (i) {
      final base = sin(i / 3) * 0.2 + 0.7;
      final noise = (_rng.nextDouble() - 0.5) * 0.06;
      final v = (base + noise).clamp(0.0, 1.0);
      return v.toDouble();
    });
  }

  late final List<_StockRowItem> _data = List.generate(15, (i) {
    final idx = i + 1;
    return _StockRowItem(id: "$idx", symbol: "TSLA", datetime: "23 SEP 15:29:59", price: 910.89, change: 17.8, changePct: 33, logoAsset: AppAssets.teslaLogo, spark: _makeSpark());
  });

  void _openStockDetails(_StockRowItem item) {
    Navigator.pushNamed(context, "StockDetails", arguments: {"symbol": item.symbol});
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);
    final border = AppColors.border(context);
    final card = AppColors.card(context);

    return AppScaffold(
      title: "Live Pulse",
      menuKey: "live_pulse",
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: const SystemUiOverlayStyle(statusBarColor: Colors.transparent, statusBarIconBrightness: Brightness.dark, statusBarBrightness: Brightness.light),
        child: SafeArea(
          top: false,
          child: Container(
            color: card,
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 0),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "LIVE PULSE",
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: text),
                    ),
                    InkWell(
                      onTap: () {},
                      borderRadius: BorderRadius.circular(12),
                      child: Padding(
                        padding: const EdgeInsets.all(8),
                        child: Icon(Icons.tune_rounded, size: 24, color: AppColors.primary),
                      ),
                    ),
                  ],
                ),

                Expanded(
                  child: ListView.builder(
                    physics: const BouncingScrollPhysics(),
                    itemCount: _data.length,
                    itemBuilder: (context, i) {
                      final item = _data[i];
                      return _StockRow(item: item, border: border, text: text, sub: sub, onTap: () => _openStockDetails(item));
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

/* ===============================
   ROW WIDGET (same as RN)
================================ */
class _StockRow extends StatelessWidget {
  final _StockRowItem item;
  final Color border;
  final Color text;
  final Color sub;
  final VoidCallback onTap;

  const _StockRow({required this.item, required this.border, required this.text, required this.sub, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final isUp = item.change >= 0;
    final green = const Color(0xFF4BA338);
    final red = const Color(0xFFFF0008);

    final pillTextColor = isUp ? green : red;
    final iconBg = isUp ? green : red;

    return InkWell(
      onTap: () {
        Navigator.pushNamed(context, AppRoutes.snaptrade);
      },
      child: Container(
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: border, width: 2)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // logo
            Container(
              margin: const EdgeInsets.only(right: 12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.asset(item.logoAsset, width: 54, height: 50, fit: BoxFit.contain),
              ),
            ),

            // middle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.symbol,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text),
                  ),
                  const SizedBox(height: 4),

                  // NSE pill
                  Container(
                    width: 40,
                    height: 13,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(25.18)),
                    child: const Text(
                      "NSE",
                      style: TextStyle(color: Colors.white, fontSize: 9.5, fontWeight: FontWeight.w700, height: 1.1),
                    ),
                  ),

                  const SizedBox(height: 4),
                  Text(
                    item.datetime,
                    style: TextStyle(fontSize: 11, color: sub, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),

            // right
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  "\$${item.price.toStringAsFixed(2)}",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: text),
                ),
                const SizedBox(height: 6),

                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 18,
                      height: 18,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(3)),
                      child: Icon(isUp ? Icons.arrow_upward : Icons.arrow_downward, size: 12, color: Colors.white),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      "${isUp ? "+" : ""}${item.change.toStringAsFixed(1)} (${item.changePct}%)",
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: pillTextColor),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
