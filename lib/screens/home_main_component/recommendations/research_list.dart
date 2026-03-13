import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../widgets/loader.dart';

class ResearchItem {
  final String id;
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

  const ResearchItem({
    required this.id,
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
  });

  factory ResearchItem.fromJson(Map<String, dynamic> json) {
    final recommendationType =
        (json['recommendation_type'] as List?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return ResearchItem(
      id: (json['id'] ?? json['narration_id'] ?? '').toString(),
      title: (json['stock_name'] ?? 'N/A').toString(),
      date: _formatDate(json['created_at']?.toString()),
      cash: recommendationType.isNotEmpty
          ? recommendationType.join(" | ")
          : '-',
      buyPrice: (json['entry_price'] ?? '-').toString(),
      targetPrice: (json['targets'] ?? '-').toString(),
      stopLoss: (json['stop_loss'] ?? '-').toString(),
      description: (json['rational'] ?? 'No rationale available').toString(),
      subDescription: (json['partial_profit'] ?? 'No partial profit details')
          .toString(),
      website: (json['plan_type'] ?? 'Pridecons').toString(),
      target2: json['targets2']?.toString(),
      target3: json['targets3']?.toString(),
      status: (json['status'] ?? '').toString(),
      planType: (json['plan_type'] ?? '').toString(),
      recommendationType: recommendationType,
      graphUrl: json['graph']?.toString(),
      partialProfit: json['partial_profit']?.toString(),
    );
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
    "6 Months",
    "3 Months",
    "Past Week",
  ];

  @override
  Widget build(BuildContext context) {
    final double w = MediaQuery.of(context).size.width;
    final bool isWebLayout = kIsWeb || w >= 900;
    final borderColor = AppColors.primary;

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
              : widget.data.isEmpty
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
                            Icons.search_off,
                            size: 40,
                            color: Colors.grey,
                          ),
                          const SizedBox(height: 10),
                          Text(
                            "No research found",
                            style: TextStyle(color: AppColors.text(context)),
                          ),
                        ],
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
                    Align(
                      alignment: Alignment.center,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: isWebLayout ? 700 : w,
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "${widget.data.length} Research Available",
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.text(context),
                                ),
                              ),
                              Icon(
                                AppIcons.featherSliders,
                                size: 20,
                                color: AppColors.primary,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ...widget.data.map((item) {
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
                                      Container(
                                        width: 42,
                                        height: 42,
                                        decoration: BoxDecoration(
                                          gradient: const LinearGradient(
                                            colors: [
                                              Color(0xFFFFB74D),
                                              Color(0xFFFF9800),
                                            ],
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            21,
                                          ),
                                        ),
                                        alignment: Alignment.center,
                                        child: Text(
                                          item.title.isNotEmpty
                                              ? item.title[0].toUpperCase()
                                              : "T",
                                          style: const TextStyle(
                                            color: Colors.white,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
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
                                        const SizedBox(height: 6),
                                        Text(
                                          item.subDescription,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w600,
                                            height: 1.3,
                                            color: AppColors.textMuted(context),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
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
      useSafeArea: false,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.35),
      builder: (_) {
        return DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.6,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Container(
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(24),
                ),
              ),
              child: Column(
                children: [
                  const SizedBox(height: 6),
                  Container(
                    width: 46,
                    height: 5,
                    decoration: BoxDecoration(
                      color: AppColors.textMuted(context).withOpacity(0.25),
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      controller: scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFFFFB74D),
                                      Color(0xFFFF9800),
                                    ],
                                  ),
                                  borderRadius: BorderRadius.circular(24),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  item.title.isNotEmpty
                                      ? item.title[0].toUpperCase()
                                      : "T",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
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
                              _buildStatusBadge(context, item.status),
                            ],
                          ),
                          const SizedBox(height: 18),
                          _buildBottomTags(context, item),
                          const SizedBox(height: 18),
                          _sectionCard(
                            context,
                            title: "Rationale",
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  item.description,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context),
                                  ),
                                ),
                                const SizedBox(height: 8),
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
                                _detailRow(
                                  context,
                                  "Partial Profit",
                                  (item.partialProfit ?? "").isEmpty
                                      ? "-"
                                      : item.partialProfit!,
                                ),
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
                                padding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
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
                ],
              ),
            );
          },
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
