// lib/screens/terms/terms_conditions_screen.dart
import 'package:flutter/material.dart';

import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class TermsConditionsScreen extends StatefulWidget {
  const TermsConditionsScreen({super.key});

  @override
  State<TermsConditionsScreen> createState() => _TermsConditionsScreenState();
}

class _TermsConditionsScreenState extends State<TermsConditionsScreen> {
  int? expandedId = 1;

  void toggleExpand(int id) {
    setState(() => expandedId = (expandedId == id) ? null : id);
  }

  final List<_TermItem> termsData = const [
    _TermItem(
      id: 1,
      title: "Availing the Research Services",
      content:
          "By accepting delivery of the research service, the client confirms that he/she has elected to subscribe to the research service of the RA at his/her sole discretion. RA confirms that research services shall be rendered in accordance with the applicable provisions of the RA Regulations.",
    ),
    _TermItem(
      id: 2,
      title: "Obligations on RA",
      content:
          "RA and client shall be bound by the SEBI Act and all the applicable rules and regulations of SEBI, including the RA Regulations and relevant notifications of the Government, as may be in force, from time to time.",
    ),
    _TermItem(
      id: 3,
      title: "Client Information and KYC",
      content:
          "The client shall furnish all such details in full as may be required by the RA in its standard form with supporting details, if required, as may be made mandatory by RAASB / SEBI from time to time.\n\nRA shall collect, store, upload, and check KYC records of the clients with KYC Registration Agency (KRA) as specified by SEBI from time to time.",
    ),
    _TermItem(
      id: 4,
      title: "Standard Terms of Service",
      content:
          "The consent of client shall be taken on the following understanding:\n\n"
          "“I / We have read and understood the terms and conditions applicable to a research analyst as defined under regulation 2(1)(u) of the SEBI (Research Analyst) Regulations, 2014, including the fee structure.\n\n"
          "I/We are subscribing to the research services for our own benefits and consumption, and any reliance placed on the research report provided by research analyst shall be as per our own judgement and assessment of the conclusions contained in the research report.\n\n"
          "I/We understand that –\n"
          "Any investment made based on the recommendations in the research report are subject to market risk.\n"
          "Recommendations in the research report do not provide any assurance of returns.\n"
          "There is no recourse to claim any losses incurred on the investments made based on the recommendations in the research report.”",
    ),
    _TermItem(
      id: 5,
      title: "Declaration of the RA",
      content:
          "It is duly registered with SEBI as an RA pursuant to the SEBI (Research Analysts) Regulations, 2014 and its registration details are: (registration number, registration date);\n\n"
          "It has registration and qualifications required to render the services contemplated under the RA Regulations, and the same are valid and subsisting;\n\n"
          "Research analyst services provided by it do not conflict with or violate any provision of law, rule or regulation, contract, or other instrument to which it is a party or to which any of its property is or may be subject;\n\n"
          "The maximum fee that may be charged by RA is ₹1.51 lakhs per annum per family of client.\n\n"
          "The recommendations provided by RA do not provide any assurance of returns.\n\n"
          "Additional Declaration (If RA is an Individual)\n"
          "It is not engaged in any additional professional or business activities, on a whole-time basis or in an executive capacity, which interfere with / influence or have the potential to interfere with / influence the independence of research report and/or recommendations contained therein.",
    ),
    _TermItem(
      id: 6,
      title: "Consideration & Refund Policy",
      content:
          "The client shall duly pay to RA, the agreed fees for the services that RA renders to the client and statutory charges, as applicable. Such fees and statutory charges shall be payable.\n\n"
          "Refund Policy\n"
          "We value our customers and are committed to providing services. Our clients need to realize that we do not offer a 100% guarantee on our calls and hence cannot offer any refund on subscriptions regardless of the individual client's performance. Once a service has been subscribed to and a payment has been made for the same, it can't be canceled or refunded in any case.\n\n"
          "If for some unforeseen reason, the client is not satisfied with our services, they may call us to seek direction on future calls. We will give our best effort to increase the satisfaction levels in such cases. However, any request by the client to cancel a service or get a refund will NOT be accepted in any case.",
    ),
  ];

  final List<_RefundItem> refundData = const [
    _RefundItem(
      id: 1,
      title: "IMPORTANT NOTICE",
      content:
          "There is no refund possible in any case whatsoever. Kindly make the payment after reading all terms and conditions, disclaimers and refund policy.",
      isImportant: true,
    ),
    _RefundItem(
      id: 2,
      title: "No Cancellation / No Refund",
      content:
          "Once a service has been subscribed to and payment has been made, it cannot be canceled or refunded in any case. Pride Trading Consultancy Pvt. Ltd. does not offer guaranteed returns and therefore does not accept refund requests based on individual client performance.",
      isImportant: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final bool isWeb = w >= 900;
    final double sidePad = isWeb ? 18 : 14;

    return AppScaffold(
      title: "Terms & Conditions",
      menuKey: "terms",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePad, 8, sidePad, 22),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWeb ? 720 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Research Analyst Terms & Client Agreement",
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text(context),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "Please read these terms carefully before subscribing to any research services of Pride Trading Consultancy Pvt. Ltd. They define the obligations of the Research Analyst and the rights and responsibilities of the client.",
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.5,
                            color: AppColors.textMuted(context),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border(context)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Sections",
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text(context),
                          ),
                        ),
                        const SizedBox(height: 10),
                        ...termsData.map(
                          (item) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                SizedBox(
                                  width: 26,
                                  child: Text(
                                    "${item.id}.",
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFF7A600),
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Text(
                                    item.title,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.text(context),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Terms of Service",
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text(context),
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7A600),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          "${termsData.length}",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Quick navigation on the left • Scroll to read all sections",
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textMuted(context),
                    ),
                  ),
                  const SizedBox(height: 14),

                  ...termsData.map((item) {
                    final isExpanded = expandedId == item.id;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ExpandCard(
                        isExpanded: isExpanded,
                        title: item.title,
                        content: item.content,
                        onTap: () => toggleExpand(item.id),
                      ),
                    );
                  }),

                  const SizedBox(height: 6),
                  Text(
                    "Refund Policy",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 12),

                  ...refundData.map((item) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 15),
                      child: _RefundCard(item: item),
                    );
                  }),

                  const SizedBox(height: 4),
                  Text(
                    "Before Making Payment",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text(context),
                    ),
                  ),
                  const SizedBox(height: 10),

                  const _BeforePaymentCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ExpandCard extends StatelessWidget {
  final bool isExpanded;
  final String title;
  final String content;
  final VoidCallback onTap;

  const _ExpandCard({
    required this.isExpanded,
    required this.title,
    required this.content,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isExpanded
                  ? const Color(0xFFF7A600)
                  : AppColors.border(context),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: isDark
                    ? Colors.black.withOpacity(0.18)
                    : const Color(0x0D000000),
                blurRadius: 4,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF7A600),
                      borderRadius: BorderRadius.circular(38),
                    ),
                    alignment: Alignment.center,
                    child: Icon(
                      AppIcons.featherFileText,
                      size: 26,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.text(context),
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    size: 40,
                    color: AppColors.textMuted(context),
                  ),
                ],
              ),
              if (isExpanded) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Section",
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      color: const Color(0xFFF7A600),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textMuted(context),
                    height: 1.55,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RefundCard extends StatelessWidget {
  final _RefundItem item;
  const _RefundCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    final borderColor = item.isImportant
        ? const Color(0xFFFF0008)
        : const Color(0xFFFDAF17);

    final bg = item.isImportant
        ? (isDark ? const Color(0xFF2A1616) : const Color(0xFFFFF1F1))
        : AppColors.card(context);

    final iconBg = item.isImportant
        ? const Color(0xFFFF0008)
        : const Color(0xFFF7A600);

    final titleColor = item.isImportant
        ? const Color(0xFFFF4D57)
        : AppColors.text(context);

    final contentColor = item.isImportant
        ? const Color(0xFFFF7C84)
        : AppColors.textMuted(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Icon(
                  AppIcons.featherAlertCircle,
                  size: 18,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    color: titleColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            item.content,
            style: TextStyle(
              fontSize: 14,
              color: contentColor,
              height: 1.45,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _BeforePaymentCard extends StatelessWidget {
  const _BeforePaymentCard();

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFF7A600), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                width: 45,
                height: 45,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7A600),
                  borderRadius: BorderRadius.circular(8),
                ),
                alignment: Alignment.center,
                child: Icon(
                  AppIcons.featherBarChart2,
                  size: 22,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: const Color(0xFFFF0008),
                      width: 1,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 20,
                        color: Colors.red,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          "There is no refund possible in any case whatsoever.",
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: isDark
                                ? const Color(0xFFFF7C84)
                                : const Color(0xFFFF0008),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _BeforePaymentBullet(
            text: "Read all information about our services and support.",
          ),
          _BeforePaymentBullet(
            text: "Read our Terms and Conditions.",
          ),
          _BeforePaymentBullet(
            text: "Read our Privacy Policy and Refund Policy.",
          ),
          const SizedBox(height: 10),
          Text(
            "Kindly make the payment only after reading all terms and conditions, disclaimers and refund policy carefully.",
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textMuted(context),
              height: 1.45,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}

class _BeforePaymentBullet extends StatelessWidget {
  final String text;

  const _BeforePaymentBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(top: 2),
            child: Icon(
              Icons.check_circle,
              size: 16,
              color: Color(0xFFF7A600),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: AppColors.textMuted(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TermItem {
  final int id;
  final String title;
  final String content;

  const _TermItem({
    required this.id,
    required this.title,
    required this.content,
  });
}

class _RefundItem {
  final int id;
  final String title;
  final String content;
  final bool isImportant;

  const _RefundItem({
    required this.id,
    required this.title,
    required this.content,
    required this.isImportant,
  });
}