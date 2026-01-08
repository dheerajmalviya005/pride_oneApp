import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../../../core/constants/colors.dart';
import '../../../core/constants/app_icons.dart';

class ResearchItem {
  final String id;
  final String title;
  final String date;

  final String cash; // ✅ ADD

  final String buyPrice;
  final String targetPrice;
  final String stopLoss;
  final String description;
  final String subDescription;
  final String website;

  const ResearchItem({
    required this.id,
    required this.title,
    required this.date,

    required this.cash, // ✅ ADD

    required this.buyPrice,
    required this.targetPrice,
    required this.stopLoss,
    required this.description,
    required this.subDescription,
    required this.website,
  });
}

class ResearchList extends StatefulWidget {
  final List<ResearchItem> data;
  const ResearchList({super.key, required this.data});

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

    final borderColor = const Color(0xFFFFA500);
    final cardBorder = const Color(0xFFFFA500);

    return ListView(
      padding: const EdgeInsets.only(bottom: 70),
      children: [
        // ✅ horizontal filter chips container (same as RN scroll)
        Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWebLayout ? 560 : w),
            child: Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(horizontal: 0),
              padding: const EdgeInsets.symmetric(vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: borderColor, width: 1),
                borderRadius: BorderRadius.circular(12),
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
                          onTap: () => setState(() => selectedTimeFilter = f),
                          borderRadius: BorderRadius.circular(10),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 6,
                            ),
                            child: Text(
                              f,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: active
                                    ? FontWeight.w600
                                    : FontWeight.w500,
                                color: active
                                    ? borderColor
                                    : const Color(0xFF666666),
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

        const SizedBox(height: 12),

        // ✅ header row "100 Research Available" + sliders icon
        Align(
          alignment: Alignment.center,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: isWebLayout ? 560 : w),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "100 Research Available",
                    style: TextStyle(
                      fontSize: 16.23,
                      fontWeight: FontWeight.w700,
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

        const SizedBox(height: 12),

        // ✅ cards
        ...widget.data.map((item) {
          return Align(
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: isWebLayout ? 560 : w),
              child: Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: cardBorder, width: 1),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // header
                    Row(
                      children: [
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF6B6B),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          alignment: Alignment.center,
                          child: const Text(
                            "T",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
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
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text(context),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                item.date,
                                style: TextStyle(
                                  fontSize: 12.63,
                                  fontWeight: FontWeight.w400,
                                  color: AppColors.textMuted(context),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // price tags
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: [
                        _tag(item.cash),
                        _tag("Buy - ${item.buyPrice}"),
                        _tag("Target - ${item.targetPrice}"),
                        _tag("Stop loss - ${item.stopLoss}"),
                      ],
                    ),

                    const SizedBox(height: 12),

                    // description box
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFF8E1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: AppColors.primary, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.description,
                            style: const TextStyle(
                              fontSize: 14.42,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF333333),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            item.subDescription,
                            style: const TextStyle(
                              fontSize: 12.62,
                              fontWeight: FontWeight.w600,
                              height: 16 / 12.62,
                              color: Color(0xFF666666),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 10),

                    // visit row
                    InkWell(
                      onTap: () {
                        // future: copy/open link
                      },
                      child: Row(
                        children: [
                          Icon(
                            AppIcons.featherCopy,
                            size: 16,
                            color: AppColors.text(context),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            "Visit ",
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.text(context),
                            ),
                          ),
                          Text(
                            item.website,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                              color: AppColors.primary,
                              decoration: TextDecoration.underline,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _tag(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 9.75,
          fontWeight: FontWeight.w900,
        ),
      ),
    );
  }
}
