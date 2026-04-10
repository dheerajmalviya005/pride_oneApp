  import 'package:flutter/material.dart';
  import '../../../../core/constants/colors.dart';
  import '../top_gainers_losers_screen.dart';
  import 'stock_tooltip.dart';

  class TopLosers extends StatelessWidget {
    final List<PreopenMoverItem> items;
    final Widget Function(String symbol) logoBuilder;

    const TopLosers({super.key, required this.items, required this.logoBuilder});

    @override
    Widget build(BuildContext context) {
      final border = AppColors.isDark(context)
          ? AppColors.border(context)
          : const Color(0xFFE5E7EB);

      final text = AppColors.text(context);
      final sub = AppColors.textMuted(context);

      return ListView.separated(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        itemCount: items.length,
        separatorBuilder: (_, __) => const SizedBox(height: 0),
        itemBuilder: (_, i) {
          return _StockRow(
            item: items[i],
            border: border,
            text: text,
            sub: sub,
            logo: logoBuilder(items[i].symbol),
            onTap: () {
              showPreopenStockTooltip(
                context,
                item: items[i],
                logo: logoBuilder(items[i].symbol),
              );
            },
          );
        },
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