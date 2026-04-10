// lib/menu/side_menu_all_screen/about_us_screen.dart
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/contact_card.dart';

class AbouteUsScreen extends StatefulWidget {
  const AbouteUsScreen({super.key});

  @override
  State<AbouteUsScreen> createState() => _AbouteUsScreenState();
}

class _AbouteUsScreenState extends State<AbouteUsScreen> {
  final Map<int, bool> _expanded = {1: true};

  final List<_FoundationItem> foundationCards = [
    _FoundationItem(
      id: 1,
      title: "Our Vision",
      icon: AppIcons.featherEye,
      imageAsset: AppAssets.aboutUs1,
      description:
          "To deliver transparent, ethical and research-driven investment insights that help investors take informed decisions with confidence.",
    ),
    _FoundationItem(
      id: 2,
      title: "Our Mission",
      icon: AppIcons.featherBarChart2,
      imageAsset: AppAssets.aboutUs1,
      description:
          "To provide practical market research, disciplined analysis and investor-first support while maintaining high professional and regulatory standards.",
    ),
    _FoundationItem(
      id: 3,
      title: "Our Values",
      icon: AppIcons.featherCopy,
      imageAsset: AppAssets.aboutUs1,
      description:
          "Integrity, compliance, transparency, accountability and a long-term commitment to investor awareness form the foundation of our work.",
    ),
  ];

  final List<_WhyChooseItem> whyChoose = const [
    _WhyChooseItem(
      id: 1,
      title: "SEBI Registered Research Analyst",
      subtitle:
          "Professional, compliant and research-backed services under the applicable SEBI Research Analyst framework.",
    ),
    _WhyChooseItem(
      id: 2,
      title: "Transparent Communication",
      subtitle:
          "Clear disclosures, investor-first practices and a strong focus on responsible market participation.",
    ),
    _WhyChooseItem(
      id: 3,
      title: "Practical Market Research",
      subtitle:
          "Actionable insights built on disciplined analysis, public information and risk-aware interpretation.",
    ),
  ];

  final List<_ContactItem> contacts = const [
    _ContactItem(
      id: 1,
      title: "Office Address",
      value:
          "410–411, 4th Floor, Serene Centrum,\nNear Gangotri Exotica, Gotri, Sevasi Road,\nVADODARA, GUJARAT, 390021",
      icon: "location",
    ),
    _ContactItem(
      id: 2,
      title: "Telephone",
      value: "+91 9662767575",
      icon: "phone",
    ),
    _ContactItem(
      id: 3,
      title: "Email",
      value: "compliance@pridecons.com",
      icon: "mail",
    ),
  ];

  void _toggle(int id) {
    setState(() {
      _expanded[id] = !(_expanded[id] ?? false);
    });
  }

  Widget _sectionTitle(String a, String b) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RichText(
          text: TextSpan(
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.w700,
              color: AppColors.text(context),
            ),
            children: [
              TextSpan(text: a),
              TextSpan(
                text: b,
                style: const TextStyle(color: Color(0xFFF7A600)),
              ),
            ],
          ),
        ),
        const SizedBox(height: 5),
        Container(
          height: 4,
          width: 150,
          decoration: BoxDecoration(
            color: const Color(0xFFF7A600),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 135,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: Color(0xFFF7A600),
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13.5,
                height: 1.45,
                color: AppColors.text(context),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWeb = w >= 900;
    final sidePad = isWeb ? 18.0 : 15.0;
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "About Us",
      menuKey: "about",
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePad, 0, sidePad, 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),

              Center(
                child: Image.asset(
                  AppAssets.newlogo,
                  width: 170,
                  height: 56,
                  fit: BoxFit.contain,
                  errorBuilder: (_, __, ___) => Icon(
                    AppIcons.featherInfo,
                    size: 48,
                    color: AppColors.primary,
                  ),
                ),
              ),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: AppColors.border(context),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.18 : 0.08),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    Text(
                      "Pride Trading Consultancy Private Limited",
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      width: 180,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7A600),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    const SizedBox(height: 14),
                    _infoRow("CIN No.", "U67190GJ2022PTC130684"),
                    _infoRow("STARTUP INDIA REG", "DIPPI38800"),
                    _infoRow("Research Analyst", "Apeksha Bansal"),
                    _infoRow("Telephone", "+91 9662767575"),
                    _infoRow("Email", "compliance@pridecons.com"),
                    _infoRow("Registration No.", "INH000010362"),
                    _infoRow("Validity", "Oct 21, 2022 - Perpetual"),
                    _infoRow("BSE Enlistment No", "5634"),
                  ],
                ),
              ),

              const SizedBox(height: 16),

              

              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle("Our ", "FOUNDATION"),
              ),
              const SizedBox(height: 12),

              ...foundationCards.map((it) {
                final open = _expanded[it.id] ?? false;
                return Container(
                  margin: const EdgeInsets.only(bottom: 18),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: AppColors.border(context)),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(isDark ? 0.18 : 0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7A600),
                              borderRadius: BorderRadius.circular(22),
                            ),
                            child: Icon(
                              it.icon,
                              size: 24,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              it.title,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.text(context),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _toggle(it.id),
                            borderRadius: BorderRadius.circular(22),
                            child: SizedBox(
                              width: 42,
                              height: 42,
                              child: Center(
                                child: Icon(
                                  open
                                      ? AppIcons.featherChevronUp
                                      : AppIcons.featherChevronDown,
                                  size: 26,
                                  color: AppColors.textMuted(context),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (open) ...[
                        const SizedBox(height: 12),
                        Image.asset(
                          it.imageAsset,
                          width: double.infinity,
                          height: 110,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          it.description,
                          style: TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted(context),
                            height: 1.45,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),

              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle("Why Choose ", "US"),
              ),
              const SizedBox(height: 12),

              ...whyChoose.map((it) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 14),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: AppColors.card(context),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF7A600)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: const Color(0xFFF7A600).withOpacity(0.14),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          "${it.id}",
                          style: const TextStyle(
                            color: Color(0xFFF7A600),
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 6),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.title,
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w700,
                                  color: AppColors.text(context),
                                ),
                              ),
                              const SizedBox(height: 5),
                              Text(
                                it.subtitle,
                                style: TextStyle(
                                  fontSize: 14,
                                  color: AppColors.textMuted(context),
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }),

              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle("Our ", "LEADERSHIP"),
              ),
              const SizedBox(height: 12),

              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF7A600)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(isDark ? 0.18 : 0.08),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: 84,
                      height: 104,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7A600),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        AppIcons.featherUser,
                        size: 42,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "Apeksha Bansal",
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: AppColors.text(context),
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            "Research Analyst",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text(context),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            "Leading Pride Trading Consultancy Private Limited with a strong focus on compliant research, investor awareness and transparent market communication.",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: AppColors.textMuted(context),
                              height: 1.4,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7A600),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "SEBI REGISTERED",
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w700,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 14),

              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle("Get In ", "TOUCH"),
              ),
              const SizedBox(height: 12),

              ...contacts.map((c) {
                return ContactCard(
                  icon: _contactIcon(c.icon),
                  title: c.title,
                  value: c.value,
                );
              }),

              const SizedBox(height: 14),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border(context)),
                ),
                child: Text(
                  "Our past performance does not guarantee the future performance. Investment in market is subject to market risks. Not with standing all the efforts to do advance research, clients should understand that investing in market involves a risk of loss of both income and principal. Please ensure that you understand fully the risks involved in investment in market.",
                  style: TextStyle(
                    fontSize: 12.5,
                    height: 1.55,
                    color: AppColors.textMuted(context),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.card(context),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFF7A600)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Important Disclosures",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "“Registration granted by SEBI, membership of a SEBI recognized supervisory body (if any) and certification from NISM in no way guarantee performance of the intermediary or provide any assurance of returns to investors.”",
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "“Investment in securities market are subject to market risks. Read all the related documents carefully before investing.”",
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "“The securities quoted are for illustration only and are not recommendatory”",
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.5,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 18),

              Text(
                "Developed by Pride Sphere Solutions Pvt Ltd",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _contactIcon(String key) {
    switch (key) {
      case "phone":
        return AppIcons.featherPhone;
      case "mail":
        return AppIcons.featherMail;
      case "chat":
        return AppIcons.featherCopy;
      case "location":
        return Icons.location_on_outlined;
      default:
        return AppIcons.featherInfo;
    }
  }
}

class _FoundationItem {
  final int id;
  final String title;
  final IconData icon;
  final String imageAsset;
  final String description;

  const _FoundationItem({
    required this.id,
    required this.title,
    required this.icon,
    required this.imageAsset,
    required this.description,
  });
}

class _WhyChooseItem {
  final int id;
  final String title;
  final String subtitle;

  const _WhyChooseItem({
    required this.id,
    required this.title,
    required this.subtitle,
  });
}

class _ContactItem {
  final int id;
  final String icon;
  final String title;
  final String value;

  const _ContactItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.value,
  });
}