import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../top_gainers_losers_screen.dart';
import '../../../../app/routes.dart';

class PreopenStockTooltip extends StatelessWidget {
  final PreopenMoverItem item;
  final Widget? logo;

  const PreopenStockTooltip({super.key, required this.item, this.logo});

  String _price(num v) => v.toStringAsFixed(1);

  String _changeText() {
    final sign = item.changeAbs >= 0 ? "+" : "";
    return "$sign${item.changeAbs.toStringAsFixed(1)} (${sign}${item.changePct.toStringAsFixed(2)}%)";
  }

  Color _changeColor() {
    return item.changeAbs >= 0
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.14),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(color: border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            _dragHandle(isDark),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (logo != null) ...[
                    SizedBox(width: 42, height: 42, child: logo),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.companyName.isNotEmpty
                              ? item.companyName
                              : item.symbol,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: text,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${item.symbol}  •  ${item.series}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _price(item.preopenPrice),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: text,
                          ),
                        ),
                      ),
                      Text(
                        _changeText(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: _changeColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _chartBox(isDark, _changeColor()),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          context,
                          title: "Prev Close",
                          value: _price(item.prevClose),
                          valueColor: text,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _infoCard(
                          context,
                          title: "Change",
                          value:
                              "${item.changeAbs >= 0 ? "+" : ""}${item.changeAbs.toStringAsFixed(1)}",
                          valueColor: _changeColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _actionButton(
                          context,
                          title: "Watchlist",
                          filled: false,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _actionButton(
                          context,
                          title: "View details",
                          filled: true,
                          onTap: () {
                            final symbol = item.symbol.trim();
                            final name = item.companyName.trim().isNotEmpty
                                ? item.companyName.trim()
                                : symbol;

                            final imageUrl =
                                "https://pridecons.com/api/v1/static/logo/${Uri.encodeComponent(symbol)}.png";

                            Navigator.of(context).pop();

                            Future.microtask(() {
                              Navigator.of(context, rootNavigator: true)
                                  .pushNamed(
                                AppRoutes.stockdetail,
                                arguments: {
                                  "symbol": symbol,
                                  "name": name,
                                  "imageUrl": imageUrl,
                                },
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class MostTradedStockTooltip extends StatelessWidget {
  final dynamic item;
  final Widget? logo;

  const MostTradedStockTooltip({super.key, required this.item, this.logo});

  String _price(num v) => v.toStringAsFixed(1);

  String _changeText() {
    final sign = item.changeAbs >= 0 ? "+" : "";
    return "$sign${item.changeAbs.toStringAsFixed(1)} (${sign}${item.changePct.toStringAsFixed(2)}%)";
  }

  Color _changeColor() {
    return item.changeAbs >= 0
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.14),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(color: border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            _dragHandle(isDark),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (logo != null) ...[
                    SizedBox(width: 42, height: 42, child: logo),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.companyName.toString().trim().isNotEmpty
                              ? item.companyName.toString().trim()
                              : item.symbol.toString().trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: text,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${item.symbol}  •  ${item.series}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _price(item.lastPrice),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: text,
                          ),
                        ),
                      ),
                      Text(
                        _changeText(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: _changeColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _chartBox(isDark, _changeColor()),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          context,
                          title: "Prev Close",
                          value: _price(item.prevClose),
                          valueColor: text,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _infoCard(
                          context,
                          title: "Change",
                          value:
                              "${item.changeAbs >= 0 ? "+" : ""}${item.changeAbs.toStringAsFixed(1)}",
                          valueColor: _changeColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _actionButton(
                          context,
                          title: "Watchlist",
                          filled: false,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _actionButton(
                          context,
                          title: "View details",
                          filled: true,
                          onTap: () {
                            final symbol = item.symbol.toString().trim();
                            final name = item.companyName.toString().trim().isNotEmpty
                                ? item.companyName.toString().trim()
                                : symbol;

                            final imageUrl =
                                "https://pridecons.com/api/v1/static/logo/${Uri.encodeComponent(symbol)}.png";

                            Navigator.of(context).pop();

                            Future.microtask(() {
                              Navigator.of(context, rootNavigator: true)
                                  .pushNamed(
                                AppRoutes.stockdetail,
                                arguments: {
                                  "symbol": symbol,
                                  "name": name,
                                  "imageUrl": imageUrl,
                                },
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Widget _dragHandle(bool isDark) {
  return Container(
    width: 42,
    height: 4,
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF3A3A3A) : const Color(0xFFE5E7EB),
      borderRadius: BorderRadius.circular(99),
    ),
  );
}

Widget _chartBox(bool isDark, Color color) {
  return Container(
    width: double.infinity,
    height: 118,
    decoration: BoxDecoration(
      color: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF5F5F5),
      borderRadius: BorderRadius.circular(22),
    ),
    alignment: Alignment.center,
    child: CustomPaint(
      size: const Size(double.infinity, 90),
      painter: _MiniChartPainter(color: color),
    ),
  );
}

Widget _infoCard(
  BuildContext context, {
  required String title,
  required String value,
  required Color valueColor,
}) {
  final muted = AppColors.textMuted(context);
  final border = AppColors.border(context);

  return Container(
    padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
    decoration: BoxDecoration(
      border: Border.all(color: border),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: muted,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w900,
            color: valueColor,
          ),
        ),
      ],
    ),
  );
}

Widget _actionButton(
  BuildContext context, {
  required String title,
  required bool filled,
  required VoidCallback onTap,
}) {
  final border = AppColors.border(context);
  final text = AppColors.text(context);

  return InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(22),
    child: Container(
      height: 54,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: filled ? const Color(0xFF000D1F) : Colors.transparent,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: filled ? const Color(0xFF000D1F) : border),
      ),
      child: Text(
        title,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w900,
          color: filled ? Colors.white : text,
        ),
      ),
    ),
  );
}

class _MiniChartPainter extends CustomPainter {
  final Color color;

  _MiniChartPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path();
    path.moveTo(10, size.height - 20);
    path.lineTo(size.width * 0.18, size.height - 48);
    path.lineTo(size.width * 0.32, size.height - 38);
    path.lineTo(size.width * 0.46, size.height - 52);
    path.lineTo(size.width * 0.58, size.height - 50);
    path.lineTo(size.width * 0.72, 18);
    path.lineTo(size.width * 0.86, 34);
    path.lineTo(size.width - 10, 42);

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

void showPreopenStockTooltip(
  BuildContext context, {
  required PreopenMoverItem item,
  Widget? logo,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.18),
    builder: (_) {
      return PreopenStockTooltip(item: item, logo: logo);
    },
  );
}

void showMostTradedStockTooltip(
  BuildContext context, {
  required dynamic item,
  Widget? logo,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.18),
    builder: (_) {
      return MostTradedStockTooltip(item: item, logo: logo);
    },
  );
}

class MarketFilterStockTooltip extends StatelessWidget {
  final dynamic item;
  final Widget? logo;

  const MarketFilterStockTooltip({
    super.key,
    required this.item,
    this.logo,
  });

  String _price(num v) => v.toStringAsFixed(1);

  String _changeText() {
    final sign = item.changeAbs >= 0 ? "+" : "";
    return "$sign${item.changeAbs.toStringAsFixed(1)} (${sign}${item.changePct.toStringAsFixed(2)}%)";
  }

  Color _changeColor() {
    return item.changeAbs >= 0
        ? const Color(0xFF16A34A)
        : const Color(0xFFDC2626);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final muted = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return SafeArea(
      top: false,
      child: Container(
        width: double.infinity,
        margin: const EdgeInsets.fromLTRB(12, 0, 12, 12),
        decoration: BoxDecoration(
          color: card,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.14),
              blurRadius: 28,
              offset: const Offset(0, 10),
            ),
          ],
          border: Border.all(color: border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 10),
            _dragHandle(isDark),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (logo != null) ...[
                    SizedBox(width: 42, height: 42, child: logo),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.companyName.toString().trim().isNotEmpty
                              ? item.companyName.toString().trim()
                              : item.symbol.toString().trim(),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w900,
                            color: text,
                            height: 1.2,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "${item.symbol}  •  ${item.series}",
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Divider(height: 1, color: border),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
              child: Column(
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Text(
                          _price(item.price),
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                            color: text,
                          ),
                        ),
                      ),
                      Text(
                        _changeText(),
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w900,
                          color: _changeColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _chartBox(isDark, _changeColor()),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _infoCard(
                          context,
                          title: "Prev Close",
                          value: _price(item.prevClose),
                          valueColor: text,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _infoCard(
                          context,
                          title: "Change",
                          value:
                              "${item.changeAbs >= 0 ? "+" : ""}${item.changeAbs.toStringAsFixed(1)}",
                          valueColor: _changeColor(),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: _actionButton(
                          context,
                          title: "Watchlist",
                          filled: false,
                          onTap: () {},
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _actionButton(
                          context,
                          title: "View details",
                          filled: true,
                          onTap: () {
                            final symbol = item.symbol.toString().trim();
                            final name = item.companyName.toString().trim().isNotEmpty
                                ? item.companyName.toString().trim()
                                : symbol;

                            final imageUrl =
                                "https://pridecons.com/api/v1/static/logo/${Uri.encodeComponent(symbol)}.png";

                            Navigator.of(context).pop();

                            Future.microtask(() {
                              Navigator.of(context, rootNavigator: true)
                                  .pushNamed(
                                AppRoutes.stockdetail,
                                arguments: {
                                  "symbol": symbol,
                                  "name": name,
                                  "imageUrl": imageUrl,
                                },
                              );
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

void showMarketFilterStockTooltip(
  BuildContext context, {
  required dynamic item,
  Widget? logo,
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withOpacity(0.18),
    builder: (_) {
      return MarketFilterStockTooltip(
        item: item,
        logo: logo,
      );
    },
  );
}