import 'package:flutter/material.dart';
import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/constants/assets.dart';

class ReportItem {
  final String id;
  final String name;
  final String cmp;
  final String description;
  final ReportDetails? details;

  const ReportItem({
    required this.id,
    required this.name,
    required this.cmp,
    required this.description,
    this.details,
  });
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
}

class ReportsList extends StatefulWidget {
  final List<ReportItem> data;
  const ReportsList({super.key, required this.data});

  @override
  State<ReportsList> createState() => _ReportsListState();
}

class _ReportsListState extends State<ReportsList> {
  // ✅ RN: default expanded = 1
  String? expandedId = "1";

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

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: const Color(0xFFFF6B6B),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Image.asset(
                              AppAssets.prideLogo,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 10),

                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Text(
                                      item.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 12.5,
                                        color: Color(0xFF000000),
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        "CMP - ${item.cmp}",
                                        style: const TextStyle(
                                          fontSize: 7.17,
                                          fontWeight: FontWeight.w900,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 2),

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
    );
  }

  Widget _headerCard(BuildContext context) {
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
            children: const [
              Text(
                "Technical Market Outlook",
                style: TextStyle(
                  fontSize: 16.7,
                  fontWeight: FontWeight.w700,
                  color: Color(0xFF000000),
                ),
              ),
              SizedBox(height: 2),
              Text(
                "5 September 2025 - 3:23 PM",
                style: TextStyle(
                  fontSize: 10.50,
                  color: Color(0xFF555555),
                  fontWeight: FontWeight.w400,
                ),
              ),
              SizedBox(height: 2),
              Text(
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
            "\$$value",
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
}
