import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../widgets/loader.dart';
import 'package:lottie/lottie.dart';
import '../../../screens/bottom_all_navigation/main_nav.dart';

/* ================================
  LOGO URL HELPER
================================ */
const String LOGO_BASE_URL = "https://pridecons.com/api/v1/static/logo/";

String buildLogoUrl(String symbol) {
  final s = symbol.trim();
  final safe = Uri.encodeComponent(s.isEmpty ? "NA" : s);
  return "$LOGO_BASE_URL$safe.png";
}

class ResearchItem {
  final String id;
  final String symbol;
  final String title;
  final String date;
  final String cash;
  final String buyPrice;
  final String targetPrice;
  final String stopLoss;
  final String description;
  final String subDescription;
  final String website;
  final String? target2;
  final String? target3;
  final String status;
  final String planType;
  final List<String> recommendationType;
  final String? graphUrl;
  final String? partialProfit;
  final String? logoUrl;
  final DateTime? createdAtRaw;

  const ResearchItem({
    required this.id,
    required this.symbol,
    required this.title,
    required this.date,
    required this.cash,
    required this.buyPrice,
    required this.targetPrice,
    required this.stopLoss,
    required this.description,
    required this.subDescription,
    required this.website,
    this.target2,
    this.target3,
    this.status = '',
    this.planType = '',
    this.recommendationType = const [],
    this.graphUrl,
    this.partialProfit,
    this.logoUrl,
    this.createdAtRaw,
  });

  bool get hasRationale =>
      description.trim().isNotEmpty || subDescription.trim().isNotEmpty;

  factory ResearchItem.fromJson(Map<String, dynamic> json) {
    final recommendationType =
        (json['recommendation_type'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    final stockName = (json['stock_name'] ?? 'N/A').toString().trim();
    final symbol = (json['symbol'] ?? json['stock_symbol'] ?? '')
        .toString()
        .trim();
    final createdAtString = json['created_at']?.toString();

    return ResearchItem(
      id: (json['id'] ?? json['narration_id'] ?? '').toString(),
      symbol: symbol,
      title: stockName,
      date: _formatDate(createdAtString),
      cash: recommendationType.isNotEmpty
          ? recommendationType.join(" | ")
          : '-',
      buyPrice: (json['entry_price'] ?? '-').toString(),
      targetPrice: (json['targets'] ?? '-').toString(),
      stopLoss: (json['stop_loss'] ?? '-').toString(),
      description: (json['rational'] ?? '').toString().trim(),
      subDescription: (json['partial_profit'] ?? '').toString().trim(),
      website: (json['plan_type'] ?? 'Pridecons').toString(),
      target2: json['targets2']?.toString(),
      target3: json['targets3']?.toString(),
      status: (json['status'] ?? '').toString(),
      planType: (json['plan_type'] ?? '').toString(),
      recommendationType: recommendationType,
      graphUrl: json['graph']?.toString(),
      partialProfit: json['partial_profit']?.toString(),
      logoUrl:
          (json['logo'] ??
                  json['logo_url'] ??
                  json['image'] ??
                  json['image_url'])
              ?.toString(),
      createdAtRaw: _parseDate(createdAtString),
    );
  }

  static DateTime? _parseDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return null;
    try {
      return DateTime.parse(isoDate).toLocal();
    } catch (_) {
      return null;
    }
  }

  static String _formatDate(String? isoDate) {
    if (isoDate == null || isoDate.isEmpty) return '';
    try {
      final dt = DateTime.parse(isoDate).toLocal();
      final months = [
        'Jan',
        'Feb',
        'Mar',
        'Apr',
        'May',
        'Jun',
        'Jul',
        'Aug',
        'Sep',
        'Oct',
        'Nov',
        'Dec',
      ];

      final hour = dt.hour > 12 ? dt.hour - 12 : (dt.hour == 0 ? 12 : dt.hour);
      final minute = dt.minute.toString().padLeft(2, '0');
      final amPm = dt.hour >= 12 ? 'PM' : 'AM';

      return '${dt.day} ${months[dt.month - 1]} ${dt.year} - $hour:$minute $amPm';
    } catch (_) {
      return '';
    }
  }
}

class ResearchList extends StatefulWidget {
  final List<ResearchItem> data;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final Future<void> Function()? onRefresh;

  const ResearchList({
    super.key,
    required this.data,
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.onRefresh,
  });

  @override
  State<ResearchList> createState() => _ResearchListState();
}

class _ResearchListState extends State<ResearchList> {
  String selectedTimeFilter = "All Time";

  final List<String> timeFilters = const [
    "All Time",
    "Last Weeks",
    "3 Months",
    "6 Months",
  ];

  List<ResearchItem> _applyTimeFilter(List<ResearchItem> items) {
    if (selectedTimeFilter == "All Time") return items;

    final now = DateTime.now();
    DateTime startDate;

    switch (selectedTimeFilter) {
      case "Last Weeks":
        startDate = now.subtract(const Duration(days: 7));
        break;
      case "3 Months":
        startDate = DateTime(now.year, now.month - 3, now.day);
        break;
      case "6 Months":
        startDate = DateTime(now.year, now.month - 6, now.day);
        break;
      default:
        return items;
    }

    return items.where((item) {
      if (item.createdAtRaw == null) return true;
      return item.createdAtRaw!.isAfter(startDate) ||
          item.createdAtRaw!.isAtSameMomentAs(startDate);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final bool isWebLayout = kIsWeb || w >= 900;
    final borderColor = AppColors.primary;

    final filteredData = _applyTimeFilter(widget.data);

    if (widget.isLoading) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 70),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => _researchSkeletonCard(context),
      );
    }

    return Stack(
      children: [
        RefreshIndicator(
          color: AppColors.primary,
          onRefresh: widget.onRefresh ?? () async {},
          child: widget.error != null
              ? ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 20),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.card(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.25),
                          width: 1,
                        ),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            widget.error!,
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.text(context)),
                          ),
                          const SizedBox(height: 12),
                          ElevatedButton(
                            onPressed: widget.onRefresh,
                            child: const Text("Retry"),
                          ),
                        ],
                      ),
                    ),
                  ],
                )
              : filteredData.isEmpty
              ? ListView(
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWebLayout ? 700 : w,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: borderColor.withOpacity(0.25),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            color: AppColors.card(context),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                              children: [
                                const SizedBox(width: 6),
                                ...timeFilters.map((f) {
                                  final active = selectedTimeFilter == f;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => selectedTimeFilter = f,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.primary.withOpacity(
                                                  0.12,
                                                )
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          f,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: active
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: active
                                                ? borderColor
                                                : AppColors.textMuted(context),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(width: 6),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(
                      height: MediaQuery.of(context).size.height,
                      child: Align(
                        alignment: Alignment.topCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(
                            top: 20,
                          ), // 👈 top 10px
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: AppColors.card(context),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SizedBox(
                                  height: 240,
                                  width: 240,
                                  child: Lottie.network(
                                    'https://lottie.host/ac5802b3-9771-4cf5-a17a-2237249e07d3/RSCQ9155I9.json',
                                    repeat: true,
                                    animate: true,
                                    frameRate: FrameRate.max,
                                  ),
                                ),
                                
                                /// 🔥 CTA Button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton(
                                    onPressed: () {
                                      Navigator.pushReplacement(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) => MainNav(
                                            initialIndex: 2,
                                          ), // 👈 PlanGridScreen
                                        ),
                                      );
                                    },

                                    style: ElevatedButton.styleFrom(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 12,
                                      ),
                                      backgroundColor: AppColors.primary,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      elevation: 0,
                                    ),

                                    child: const Text(
                                      "Activate Research Services",
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                                ),

                                const SizedBox(height: 4),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(bottom: 70),
                  children: [
                    Align(
                      alignment: Alignment.center,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWebLayout ? 700 : w,
                        ),
                        child: Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 6),
                          decoration: BoxDecoration(
                            border: Border.all(
                              color: borderColor.withOpacity(0.25),
                              width: 1,
                            ),
                            borderRadius: BorderRadius.circular(14),
                            color: AppColors.card(context),
                          ),
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Row(
                              children: [
                                const SizedBox(width: 6),
                                ...timeFilters.map((f) {
                                  final active = selectedTimeFilter == f;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () => setState(
                                        () => selectedTimeFilter = f,
                                      ),
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color: active
                                              ? AppColors.primary.withOpacity(
                                                  0.12,
                                                )
                                              : Colors.transparent,
                                          borderRadius: BorderRadius.circular(
                                            10,
                                          ),
                                        ),
                                        child: Text(
                                          f,
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: active
                                                ? FontWeight.w700
                                                : FontWeight.w500,
                                            color: active
                                                ? borderColor
                                                : AppColors.textMuted(context),
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                                const SizedBox(width: 6),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...filteredData.map((item) {
                      return Align(
                        alignment: Alignment.center,
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxWidth: isWebLayout ? 700 : w,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(18),
                            onTap: () =>
                                _openResearchBottomSheet(context, item),
                            child: Container(
                              width: double.infinity,
                              margin: const EdgeInsets.only(bottom: 16),
                              padding: const EdgeInsets.all(16),
                              decoration: BoxDecoration(
                                color: AppColors.card(context),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: AppColors.primary.withOpacity(0.18),
                                  width: 1,
                                ),
                                boxShadow: [
                                  if (!AppColors.isDark(context))
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.04),
                                      blurRadius: 18,
                                      offset: const Offset(0, 8),
                                    ),
                                ],
                                gradient: AppColors.isDark(context)
                                    ? null
                                    : const LinearGradient(
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                        colors: [
                                          Color(0xFFFFFFFF),
                                          Color(0xFFFFFBF5),
                                        ],
                                      ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      CompanyLogo(
                                        companyName: item.title,
                                        symbol: item.symbol,
                                        logoUrl: item.logoUrl,
                                        size: 42,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              item.title,
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.w800,
                                                color: AppColors.text(context),
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              item.date,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w500,
                                                color: AppColors.textMuted(
                                                  context,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      _buildStatusBadge(context, item.status),
                                    ],
                                  ),
                                  if (item.hasRationale) ...[
                                    const SizedBox(height: 14),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: AppColors.isDark(context)
                                            ? const Color(0xFF1C1C1C)
                                            : const Color(0xFFFFFBF5),
                                        borderRadius: BorderRadius.circular(12),
                                        border: Border.all(
                                          color: AppColors.primary.withOpacity(
                                            0.22,
                                          ),
                                          width: 1,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          if (item.description
                                              .trim()
                                              .isNotEmpty)
                                            Text(
                                              item.description,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 14.2,
                                                fontWeight: FontWeight.w700,
                                                color: AppColors.text(context),
                                              ),
                                            ),
                                          if (item.description
                                                  .trim()
                                                  .isNotEmpty &&
                                              item.subDescription
                                                  .trim()
                                                  .isNotEmpty)
                                            const SizedBox(height: 6),
                                          if (item.subDescription
                                              .trim()
                                              .isNotEmpty)
                                            Text(
                                              item.subDescription,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: FontWeight.w600,
                                                height: 1.3,
                                                color: AppColors.textMuted(
                                                  context,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.touch_app_rounded,
                                        size: 16,
                                        color: AppColors.primary,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        "Tap to view details",
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.w700,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
        ),
        if (widget.isRefreshing)
          Positioned(
            top: 8,
            left: 0,
            right: 0,
            child: Center(
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.92),
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildStatusBadge(BuildContext context, String status) {
    final normalized = status.trim().toUpperCase();

    Color bgColor;
    Color textColor;
    IconData icon;
    String label;

    switch (normalized) {
      case 'OPEN':
        bgColor = const Color(0xFFE8F5E9);
        textColor = const Color(0xFF2E7D32);
        icon = Icons.trending_up_rounded;
        label = 'OPEN';
        break;
      case 'CLOSED':
        bgColor = const Color(0xFFFFEBEE);
        textColor = const Color(0xFFC62828);
        icon = Icons.lock_outline_rounded;
        label = 'CLOSED';
        break;
      case 'HOLD':
        bgColor = const Color(0xFFFFF8E1);
        textColor = const Color(0xFFF57F17);
        icon = Icons.pause_circle_outline_rounded;
        label = 'HOLD';
        break;
      default:
        bgColor = const Color(0xFFEDE7F6);
        textColor = const Color(0xFF5E35B1);
        icon = Icons.info_outline_rounded;
        label = normalized.isEmpty ? 'N/A' : normalized;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: textColor.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: textColor),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              color: textColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  void _openResearchBottomSheet(BuildContext context, ResearchItem item) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) {
        final mq = MediaQuery.of(context);
        final bottomInset = mq.viewInsets.bottom;
        final maxHeight = mq.size.height * 0.82;

        return AnimatedPadding(
          duration: const Duration(milliseconds: 150),
          curve: Curves.easeOut,
          padding: EdgeInsets.only(bottom: bottomInset),
          child: Container(
            decoration: BoxDecoration(
              color: AppColors.card(context),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(24),
              ),
            ),
            child: SafeArea(
              top: false,
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    16,
                    8,
                    16,
                    16 + mq.padding.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Center(
                        child: Container(
                          width: 46,
                          height: 5,
                          decoration: BoxDecoration(
                            color: AppColors.textMuted(
                              context,
                            ).withOpacity(0.25),
                            borderRadius: BorderRadius.circular(999),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CompanyLogo(
                            companyName: item.title,
                            symbol: item.symbol,
                            logoUrl: item.logoUrl,
                            size: 48,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.title,
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w900,
                                    color: AppColors.text(context),
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  item.date,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textMuted(context),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          _buildStatusBadge(context, item.status),
                        ],
                      ),
                      const SizedBox(height: 18),
                      _buildBottomTags(context, item),
                      if (item.hasRationale) ...[
                        const SizedBox(height: 18),
                        _sectionCard(
                          context,
                          title: "Rationale",
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.description.trim().isNotEmpty)
                                Text(
                                  item.description,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                              if (item.description.trim().isNotEmpty &&
                                  item.subDescription.trim().isNotEmpty)
                                const SizedBox(height: 8),
                              if (item.subDescription.trim().isNotEmpty)
                                Text(
                                  item.subDescription,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                    height: 1.35,
                                    color: AppColors.textMuted(context),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                      const SizedBox(height: 14),
                      _sectionCard(
                        context,
                        title: "Plan Details",
                        child: Column(
                          children: [
                            _detailRow(
                              context,
                              "Plan",
                              item.website.isEmpty ? "-" : item.website,
                            ),
                            _detailRow(
                              context,
                              "Plan Type",
                              item.planType.isEmpty ? "-" : item.planType,
                            ),
                            _detailRow(
                              context,
                              "Status",
                              item.status.isEmpty ? "-" : item.status,
                            ),
                            // _detailRow(
                            //   context,
                            //   "Partial Profit",
                            //   (item.partialProfit ?? "").isEmpty
                            //       ? "-"
                            //       : item.partialProfit!,
                            // ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: const Text(
                            "Close",
                            style: TextStyle(fontWeight: FontWeight.w900),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildBottomTags(BuildContext context, ResearchItem item) {
    final tags = <Widget>[
      _marketTag(
        item.cash,
        bgColor: const Color(0xFFFFF3E0),
        textColor: const Color(0xFFE65100),
        borderColor: const Color(0xFFFFB74D),
        expandToWidth: true,
      ),
      _marketTag(
        "Buy - ${item.buyPrice}",
        bgColor: const Color(0xFFE3F2FD),
        textColor: const Color(0xFF1565C0),
        borderColor: const Color(0xFF64B5F6),
        expandToWidth: true,
      ),
      _marketTag(
        "Target - ${item.targetPrice}",
        bgColor: const Color(0xFFE8F5E9),
        textColor: const Color(0xFF2E7D32),
        borderColor: const Color(0xFF81C784),
        expandToWidth: true,
      ),
      _marketTag(
        "SL - ${item.stopLoss}",
        bgColor: const Color(0xFFFFEBEE),
        textColor: const Color(0xFFC62828),
        borderColor: const Color(0xFFE57373),
        expandToWidth: true,
      ),
      if ((item.target2 ?? '').isNotEmpty)
        _marketTag(
          "Target 2 - ${item.target2}",
          bgColor: const Color(0xFFE8F5E9),
          textColor: const Color(0xFF2E7D32),
          borderColor: const Color(0xFF81C784),
          expandToWidth: true,
        ),
      if ((item.target3 ?? '').isNotEmpty)
        _marketTag(
          "Target 3 - ${item.target3}",
          bgColor: const Color(0xFFE8F5E9),
          textColor: const Color(0xFF2E7D32),
          borderColor: const Color(0xFF81C784),
          expandToWidth: true,
        ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 8.0;
        final itemWidth = (constraints.maxWidth - spacing) / 2;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: tags
              .map((e) => SizedBox(width: itemWidth, child: e))
              .toList(),
        );
      },
    );
  }

  Widget _sectionCard(
    BuildContext context, {
    required String title,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.isDark(context)
            ? const Color(0xFF1C1C1C)
            : const Color(0xFFFFFBF5),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.primary.withOpacity(0.16)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w900,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  Widget _detailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 95,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w700,
                color: AppColors.textMuted(context),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w800,
                color: AppColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _marketTag(
    String text, {
    required Color bgColor,
    required Color textColor,
    required Color borderColor,
    bool expandToWidth = false,
  }) {
    return Container(
      width: expandToWidth ? double.infinity : null,
      height: 34,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: TextStyle(
          color: textColor,
          fontSize: 10,
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }

  Widget _researchSkeletonCard(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: AppColors.primary.withOpacity(0.18),
          width: 1,
        ),
      ),
      child: const Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SkeletonCircle(size: 40),
              SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 130, height: 14),
                    SizedBox(height: 8),
                    SkeletonLine(width: 160, height: 10),
                  ],
                ),
              ),
            ],
          ),
          SizedBox(height: 12),
          SkeletonBox(height: 70, radius: 8),
          SizedBox(height: 10),
          SkeletonLine(width: 120, height: 12),
        ],
      ),
    );
  }
}

class CompanyLogo extends StatelessWidget {
  final String companyName;
  final String symbol;
  final String? logoUrl;
  final double size;

  const CompanyLogo({
    super.key,
    required this.companyName,
    required this.symbol,
    this.logoUrl,
    this.size = 42,
  });

  String _initials(String text) {
    final cleaned = text.trim();
    if (cleaned.isEmpty) return "NA";

    final parts = cleaned
        .split(RegExp(r'\s+'))
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.length == 1) {
      return parts.first.length >= 2
          ? parts.first.substring(0, 2).toUpperCase()
          : parts.first.toUpperCase();
    }
    return (parts[0][0] + parts[1][0]).toUpperCase();
  }

  Widget _fallback() {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFB74D), Color(0xFFFF9800)],
        ),
        borderRadius: BorderRadius.circular(size / 2),
      ),
      alignment: Alignment.center,
      child: Text(
        _initials(companyName),
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: size * 0.32,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final resolvedLogo = (logoUrl != null && logoUrl!.trim().isNotEmpty)
        ? logoUrl!.trim()
        : buildLogoUrl(symbol);

    return ClipRRect(
      borderRadius: BorderRadius.circular(size / 2),
      child: Image.network(
        resolvedLogo,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => _fallback(),
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return _fallback();
        },
      ),
    );
  }
}
