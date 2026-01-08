import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';

import '../../../core/constants/assets.dart';
import 'color_calender.dart';

/* ================================
  LOGO URL HELPER
================================ */
const String LOGO_BASE_URL = "https://api.pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$LOGO_BASE_URL$safe.png";
}

/* ================================
  PRIDE LOGO using cached_network_image
================================ */

class PrideLogo extends StatelessWidget {
  final String symbol;
  final double size;

  const PrideLogo({super.key, required this.symbol, this.size = 34});

  String _initials() {
    final s = symbol.trim();
    if (s.isEmpty) return "NA";
    return s.length <= 3 ? s.toUpperCase() : s.substring(0, 3).toUpperCase();
  }

  Widget _placeholder() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF2F4F7), // Light gray for placeholder
        borderRadius: BorderRadius.circular(size),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(),
        style: const TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w900,
          color: Color(0xFF111827),
          letterSpacing: 0.4,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final url = buildLogoUrl(symbol);

    return SizedBox(
      width: size,
      height: size,
      child: CachedNetworkImage(
        imageUrl: url,
        width: size,
        height: size,
        fit: BoxFit.contain,
        placeholder: (context, url) => _placeholder(),
        errorWidget: (context, url, error) => _placeholder(),
        httpHeaders: {'Accept': 'image/*'},
        cacheKey: url,
        maxWidthDiskCache: (size * MediaQuery.of(context).devicePixelRatio)
            .round(),
        maxHeightDiskCache: (size * MediaQuery.of(context).devicePixelRatio)
            .round(),
      ),
    );
  }
}

class CorporateCalendarMain extends StatefulWidget {
  final Map<String, dynamic> item;
  final int index;
  final bool isLast;

  const CorporateCalendarMain({
    super.key,
    required this.item,
    required this.index,
    required this.isLast,
  });

  @override
  State<CorporateCalendarMain> createState() => _CorporateCalendarMainState();
}

class _CorporateCalendarMainState extends State<CorporateCalendarMain> {
  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r"\s+")).take(2).toList();
    final initials = parts
        .map((p) => p.isNotEmpty ? p[0].toUpperCase() : "")
        .join();
    return initials.isEmpty ? "C" : initials;
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;

    // Extract data from API response
    final String stockName = (item["stockName"] ?? item["stockShortName"] ?? "")
        .toString();
    final String company = stockName.isNotEmpty
        ? stockName
        : (item["company"] ?? "").toString();
    final String type =
        (item["resultType"] ?? item["eventType"] ?? item["type"] ?? "")
            .toString();
    final String symbol =
        (item["symbol"] ?? item["mcSymbol"] ?? item["scId"] ?? "").toString();

    // Price and change data
    final double price = (item["ltp"] is num)
        ? (item["ltp"] as num).toDouble()
        : (item["price"] is num)
        ? (item["price"] as num).toDouble()
        : 0;

    final double change = (item["change"] is num)
        ? (item["change"] as num).toDouble()
        : (item["changeAbs"] is num)
        ? (item["changeAbs"] as num).toDouble()
        : 0;

    // Calculate percentage change
    final double changePct = price > 0
        ? (change / price) * 100
        : (item["changePct"] is num)
        ? (item["changePct"] as num).toDouble()
        : 0;

    // Date data
    final String announced = (item["date"] ?? item["announced"] ?? "")
        .toString();
    final String exDate = (item["exDate"] ?? "").toString();

    final initials = _getInitials(company);
    final isPositive = change >= 0;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Timeline column
        SizedBox(
          width: 15,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // top line
              if (widget.index == 0)
                const SizedBox(height: 5)
              else
                Container(width: 3, height: 14, color: CalendarColors.timeline),

              // dot
              Container(
                width: 15,
                height: 15,
                decoration: BoxDecoration(
                  color: CalendarColors.timeline,
                  shape: BoxShape.circle,
                  border: Border.all(color: CalendarColors.white, width: 2),
                ),
              ),

              // bottom line
              if (widget.isLast)
                const SizedBox(height: 16)
              else
                Container(width: 3, height: 60, color: CalendarColors.timeline),
            ],
          ),
        ),

        const SizedBox(width: 10),

        // Card
        Expanded(
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: CalendarColors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: CalendarColors.cardBorder, width: 1),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    // Logo using PrideLogo widget - REMOVED PINK BG, INCREASED SIZE
                    Container(
                      width: 56, // Increased from 50
                      height: 56, // Increased from 50
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        // REMOVED: color: const Color(0xFFFDE6E6), // Pink color removed
                        borderRadius: BorderRadius.circular(12),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Center(
                        child: PrideLogo(
                          symbol: symbol,
                          size: 44, // Increased from 28
                        ),
                      ),
                    ),

                    // company + type
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            company,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 16.7,
                              fontWeight: FontWeight.w700,
                              color: CalendarColors.text,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            type,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: CalendarColors.brand,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // price + gain
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          price > 0 ? "₹${price.toStringAsFixed(2)}" : "—",
                          style: const TextStyle(
                            fontSize: 16.7,
                            fontWeight: FontWeight.w700,
                            color: CalendarColors.text,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              isPositive
                                  ? Icons.trending_up
                                  : Icons.trending_down,
                              size: 12,
                              color: isPositive
                                  ? CalendarColors.green
                                  : Colors.red,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              change != 0
                                  ? "${isPositive ? "+" : ""}₹${change.toStringAsFixed(1)} (${isPositive ? "+" : ""}${changePct.toStringAsFixed(2)}%)"
                                  : "—",
                              style: TextStyle(
                                fontSize: 11.7,
                                fontWeight: FontWeight.w600,
                                color: isPositive
                                    ? CalendarColors.green
                                    : Colors.red,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                // row2 - Dates
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Announced Date",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w300,
                              color: CalendarColors.subText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            announced.isNotEmpty ? announced : "Not Available",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: CalendarColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Ex - Date",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w300,
                              color: CalendarColors.subText,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            exDate.isNotEmpty ? exDate : "Not Available",
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w700,
                              color: CalendarColors.text,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // Symbol tag row
                Row(
                  children: [
                    Container(
                      width: 12,
                      height: 12,
                      decoration: const BoxDecoration(
                        color: Color(0xFFFFDA93), // Keep the yellow circle
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      symbol.isNotEmpty ? symbol : "N/A",
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: CalendarColors.subText,
                      ),
                    ),
                    const SizedBox(width: 8),
                    if (item["exchange"] != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF2F4F7),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          item["exchange"].toString() == "N" ? "NSE" : "BSE",
                          style: const TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: CalendarColors.subText,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
