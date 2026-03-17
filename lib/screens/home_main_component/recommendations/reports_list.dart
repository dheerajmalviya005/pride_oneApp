import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/assets.dart';
import '../../../widgets/loader.dart';

class ReportItem {
  final String id;
  final String name;
  final String cmp;
  final String description;
  final ReportDetails? details;
  final String? fileUrl;
  final String? createdAt;
  final List<String> serviceMobile;

  const ReportItem({
    required this.id,
    required this.name,
    required this.cmp,
    required this.description,
    this.details,
    this.fileUrl,
    this.createdAt,
    this.serviceMobile = const [],
  });

  factory ReportItem.fromJson(Map<String, dynamic> json) {
    final stockData = (json['stock_data'] ?? '').toString().trim();

    return ReportItem(
      id: (json['id'] ?? json['report_id'] ?? '').toString(),
      name: (json['title'] ?? 'N/A').toString(),
      cmp: '-',
      description: stockData.isNotEmpty ? stockData : 'No stock data available',
      fileUrl: json['file']?.toString(),
      createdAt: json['created_at']?.toString(),
      serviceMobile:
          (json['service_mobile'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          [],
      details: ReportDetails.fromStockData(stockData),
    );
  }
}

class ReportDetails {
  final String buy;
  final String target1;
  final String target2;
  final String stopLoss;

  const ReportDetails({
    required this.buy,
    required this.target1,
    required this.target2,
    required this.stopLoss,
  });

  factory ReportDetails.fromStockData(String stockData) {
    String buy = '-';
    String target1 = '-';
    String target2 = '-';
    String stopLoss = '-';

    final parts = stockData.split('|').map((e) => e.trim()).toList();

    for (final part in parts) {
      final lower = part.toLowerCase();

      if (lower.contains('buy above')) {
        final index = lower.indexOf('buy above');
        if (index != -1) {
          buy = part.substring(index + 'buy above'.length).trim();
        }
      } else if (lower.startsWith('target:')) {
        final targetValue = part.substring('Target:'.length).trim();
        final targets = targetValue.split('/').map((e) => e.trim()).toList();

        if (targets.isNotEmpty && targets[0].isNotEmpty) {
          target1 = targets[0];
        }
        if (targets.length > 1 && targets[1].isNotEmpty) {
          target2 = targets[1];
        }
      } else if (lower.contains('stop loss')) {
        final index = lower.indexOf('stop loss');
        if (index != -1) {
          String value = part.substring(index + 'stop loss'.length).trim();
          if (value.startsWith(':')) {
            value = value.substring(1).trim();
          }
          stopLoss = value;
        }
      }
    }

    return ReportDetails(
      buy: buy,
      target1: target1,
      target2: target2,
      stopLoss: stopLoss,
    );
  }
}

class ReportsList extends StatefulWidget {
  final List<ReportItem> data;
  final bool isLoading;
  final bool isRefreshing;
  final String? error;
  final Future<void> Function()? onRefresh;

  const ReportsList({
    super.key,
    required this.data,
    this.isLoading = false,
    this.isRefreshing = false,
    this.error,
    this.onRefresh,
  });

  @override
  State<ReportsList> createState() => _ReportsListState();
}

class _ReportsListState extends State<ReportsList> {
  String? expandedId;

  @override
  void didUpdateWidget(covariant ReportsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.data.isNotEmpty && expandedId == null) {
      expandedId = widget.data.first.id;
    }
  }

  void toggleExpand(String id) {
    setState(() {
      expandedId = expandedId == id ? null : id;
    });
  }

  String _formatKey(String key) {
    switch (key) {
      case 'buy':
        return 'Buy';
      case 'target1':
        return 'Target 1';
      case 'target2':
        return 'Target 2';
      case 'stopLoss':
        return 'Stop Loss';
      default:
        return key;
    }
  }

  String _formatDate(String? isoDate) {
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

  @override
  Widget build(BuildContext context) {
    if (widget.isLoading) {
      return ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        itemCount: 4,
        separatorBuilder: (_, __) => const SizedBox(height: 12),
        itemBuilder: (_, __) => _reportSkeletonCard(),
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
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 1),
                      ),
                      child: Column(
                        children: [
                          const Icon(
                            Icons.error_outline,
                            size: 40,
                            color: Colors.red,
                          ),
                          const SizedBox(height: 10),
                          Text(widget.error!, textAlign: TextAlign.center),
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
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primary, width: 1),
                      ),
                      child: Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: AppColors.card(
                            context,
                          ), // ✅ dark = black, light = white
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.primary,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(
                              Icons.insert_drive_file_outlined,
                              size: 40,
                              color: AppColors.textMuted(context),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              "No reports found",
                              style: TextStyle(
                                color: AppColors.text(
                                  context,
                                ), // ✅ dark = white
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: Container(
                    width: MediaQuery.of(context).size.width * 0.90,
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.primary, width: 1),
                    ),
                    child: Column(
                      children: [
                        _headerCard(context),
                        const SizedBox(height: 12),
                        ...widget.data.map((item) {
                          final isOpen = expandedId == item.id;

                          return InkWell(
                            onTap: () => toggleExpand(item.id),
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFFBEB),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: const Color(0xFFFFD46A),
                                  width: 1,
                                ),
                              ),
                              child: Column(
                                children: [
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFFF6B6B),
                                          borderRadius: BorderRadius.circular(
                                            5,
                                          ),
                                        ),
                                        child: Image.asset(
                                          AppAssets.prideLogo,
                                          fit: BoxFit.contain,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    item.name,
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      fontSize: 12.5,
                                                      color: Color(0xFF000000),
                                                    ),
                                                  ),
                                                ),
                                                const SizedBox(width: 8),
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 6,
                                                        vertical: 3,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: AppColors.primary,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          4,
                                                        ),
                                                  ),
                                                  child: const Text(
                                                    "REPORT",
                                                    style: TextStyle(
                                                      fontSize: 7.5,
                                                      fontWeight:
                                                          FontWeight.w900,
                                                      color: Colors.white,
                                                    ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              item.description,
                                              style: const TextStyle(
                                                fontSize: 11.53,
                                                color: Color(0xFF666666),
                                                fontWeight: FontWeight.w400,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 8),
                                      Icon(
                                        isOpen
                                            ? AppIcons.featherChevronUp
                                            : AppIcons.featherChevronDown,
                                        size: 16,
                                        color: const Color(0xFF000000),
                                      ),
                                    ],
                                  ),
                                  if (isOpen && item.details != null) ...[
                                    const SizedBox(height: 10),
                                    _detailsBox(context, item.details!),
                                  ],
                                ],
                              ),
                            ),
                          );
                        }),
                        const SizedBox(height: 60),
                      ],
                    ),
                  ),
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

  Widget _headerCard(BuildContext context) {
    final firstItem = widget.data.isNotEmpty ? widget.data.first : null;

    return Row(
      children: [
        Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Image.asset(AppAssets.prideLogo, fit: BoxFit.contain),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "Technical Market Outlook",
                style: TextStyle(
                  fontSize: 16.7,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF000000),
                ),
              ),
              const SizedBox(height: 2),
              Text(
                _formatDate(firstItem?.createdAt).isEmpty
                    ? "Latest research reports"
                    : _formatDate(firstItem?.createdAt),
                style: const TextStyle(
                  fontSize: 10.50,
                  color: Color(0xFF555555),
                  fontWeight: FontWeight.w400,
                ),
              ),
              const SizedBox(height: 2),
              const Text(
                "Pride Trading Consultancy Pvt. Ltd.",
                style: TextStyle(
                  fontSize: 10.50,
                  color: Color(0xFF555555),
                  fontWeight: FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: const Color(0xFFFFEFAF),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            AppIcons.featherDownload,
            size: 25,
            color: AppColors.primary,
          ),
        ),
      ],
    );
  }

  Widget _detailsBox(BuildContext context, ReportDetails d) {
    return Container(
      color: Colors.white,
      child: Column(
        children: [
          _detailRow("buy", d.buy),
          _detailRow("target1", d.target1),
          _detailRow("target2", d.target2),
          _detailRow("stopLoss", d.stopLoss),
        ],
      ),
    );
  }

  Widget _detailRow(String key, String value) {
    return Container(
      margin: const EdgeInsets.only(bottom: 6),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.primary, width: 1),
        color: Colors.white,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Text(
                _formatKey(key),
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 11.53,
                  color: Color(0xFF333333),
                ),
              ),
              const SizedBox(width: 10),
              Icon(AppIcons.antArrowRight, size: 20, color: AppColors.primary),
            ],
          ),
          Text(
            value == '-' ? value : "₹$value",
            style: const TextStyle(
              fontSize: 11.24,
              fontWeight: FontWeight.w700,
              color: Color(0xFF58BD7D),
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportSkeletonCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFFFD46A), width: 1),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              SkeletonCircle(size: 40),
              SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonLine(width: 120, height: 12),
                    SizedBox(height: 8),
                    SkeletonLine(width: double.infinity, height: 10),
                    SizedBox(height: 6),
                    SkeletonLine(width: 180, height: 10),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          const SkeletonBox(height: 42, radius: 14),
          const SizedBox(height: 8),
          const SkeletonBox(height: 42, radius: 14),
          const SizedBox(height: 8),
          const SkeletonBox(height: 42, radius: 14),
        ],
      ),
    );
  }
}
