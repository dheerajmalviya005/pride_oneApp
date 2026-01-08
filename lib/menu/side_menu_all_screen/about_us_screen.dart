// lib/menu/side_menu_all_screen/about_us_screen.dart
import 'package:flutter/material.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/contact_card.dart';

class AbouteUsScreen extends StatefulWidget {
  const AbouteUsScreen({super.key});

  @override
  State<AbouteUsScreen> createState() => _AbouteUsScreenState();
}

class _AbouteUsScreenState extends State<AbouteUsScreen> {
  final Map<int, bool> _expanded = {}; // id -> expanded
  final GlobalKey _foundationKey = GlobalKey();

  // ---- DATA (same as RN) ----
  final List<_FoundationItem> foundationCards = [
    _FoundationItem(
      id: 1,
      title: "Our Vision",
      icon: AppIcons.featherEye,
      imageAsset: AppAssets.aboutUs1, // ✅ change to your asset key
      description:
          "We aim to empower traders with clear, transparent and growth-oriented research.",
    ),
    _FoundationItem(
      id: 2,
      title: "Our Mission",
      icon: AppIcons.featherBarChart2,
      imageAsset: AppAssets.aboutUs1, // ✅ change to your asset key
      description:
          "To make trading simple and effective with deep insights and practical strategies.",
    ),
    _FoundationItem(
      id: 3,
      title: "Our Values",
      icon: AppIcons.featherCopy,
      imageAsset: AppAssets.aboutUs1, // ✅ change to your asset key
      description:
          "Integrity, transparency and commitment are the foundation of our consultancy.",
    ),
  ];

  final List<_WhyChooseItem> whyChoose = const [
    _WhyChooseItem(
      id: 1,
      title: "Professional Excellence",
      subtitle: "Invests in companies\ncommitted to sustainability",
      // image same as RN
    ),
    _WhyChooseItem(
      id: 2,
      title: "Affordable Solutions",
      subtitle: "Prioritizes assets that\ngenerate consistent income",
    ),
  ];

  final List<_ContactItem> contacts = const [
    _ContactItem(
      id: 1,
      title: "Telephone",
      value: "(702) 555-0122",
      icon: "phone",
    ),
    _ContactItem(
      id: 2,
      title: "Whatsapp",
      value: "+91 6783654889",
      icon: "chat",
    ),
    _ContactItem(
      id: 3,
      title: "Email",
      value: "prideone@gmail.com",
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
            style: const TextStyle(
              fontSize: 29.95,
              fontWeight: FontWeight.w600,
              color: Color(0xFF000000),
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
        const SizedBox(height: 4),
        // divider same as RN (width = text width in RN; here we keep as wrap)
        Container(
          height: 4,
          width: 160,
          decoration: BoxDecoration(
            color: const Color(0xFFF7A600),
            borderRadius: BorderRadius.circular(2),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final isWeb = w >= 900;
    final sidePad = isWeb ? 18.0 : 15.0;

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

              // logo
              Center(
                child: Image.asset(
                  AppAssets.newlogo, // ✅ change to your asset key
                  width: 160,
                  height: 50,
                  fit: BoxFit.contain,
                ),
              ),

              const SizedBox(height: 10),

              const Text(
                "SEBI Registered",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.46,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                ),
              ),
              const Text(
                "Research Analysts",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22.46,
                  fontWeight: FontWeight.w600,
                  color: Color(0xFF000000),
                ),
              ),

              const SizedBox(height: 12),

              Container(
                width: w * 0.9,
                height: 4,
                decoration: BoxDecoration(
                  color: const Color(0xFFF7A600),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),

              const SizedBox(height: 12),

              // about image
              ClipRRect(
                borderRadius: BorderRadius.circular(0),
                child: Image.asset(
                  AppAssets.aboutUs, // ✅ change to your asset key
                  width: double.infinity,
                  height: 180,
                  fit: BoxFit.cover,
                ),
              ),

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle("Our ", "FOUNDATION"),
              ),

              const SizedBox(height: 12),

              // foundation accordion cards
              ...foundationCards.map((it) {
                final open = _expanded[it.id] ?? false;
                return Container(
                  margin: const EdgeInsets.only(bottom: 20),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFEEEEEE)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x1A000000),
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7A600),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Icon(it.icon, size: 26, color: Colors.white),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              it.title,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF000000),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: () => _toggle(it.id),
                            borderRadius: BorderRadius.circular(22),
                            child: SizedBox(
                              width: 44,
                              height: 44,
                              child: Center(
                                child: Icon(
                                  open
                                      ? AppIcons.featherChevronUp
                                      : AppIcons.featherChevronDown,
                                  size: 28,
                                  color: const Color(0xFF333333),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),

                      if (open) ...[
                        const SizedBox(height: 10),
                        Image.asset(
                          it.imageAsset,
                          width: double.infinity,
                          height: 120,
                          fit: BoxFit.contain,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          it.description,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Color(0xFF666666),
                            height: 1.3,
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
                  margin: const EdgeInsets.only(bottom: 15),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFF7A600)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.only(right: 10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                it.title,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF000000),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                it.subtitle,
                                style: const TextStyle(
                                  fontSize: 14,
                                  color: Color(0xFF444444),
                                  height: 1.25,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      Image.asset(
                        AppAssets.aboutUs1, // same image placeholder like RN
                        width: 100,
                        height: 50,
                        fit: BoxFit.contain,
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
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: const Color(0xFFF7A600)),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 6,
                      offset: Offset(0, 2),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      width: 80,
                      height: 100,
                      decoration: BoxDecoration(
                        color: const Color(0xFFF7A600),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      alignment: Alignment.center,
                      child: Icon(
                        AppIcons.featherUser,
                        size: 40,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Ms. Aparna Bansal",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w700,
                              color: Color(0xFF000000),
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            "Founder and CEO",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                              color: Color(0xFF444444),
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            "Lorem ipsum dolor sit amet, consectetur adipiscing elit,",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w400,
                              color: Color(0xFF666666),
                            ),
                          ),
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFF7A600),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: const Text(
                              "SEBI CERTIFIED",
                              style: TextStyle(
                                fontSize: 13.58,
                                fontWeight: FontWeight.w600,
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

              const SizedBox(height: 12),

              Align(
                alignment: Alignment.centerLeft,
                child: _sectionTitle("Get In ", "TOUCH"),
              ),
              const SizedBox(height: 12),

              // ✅ ContactCard widget (your flutter one)
              ...contacts.map((c) {
                return ContactCard(
                  icon: _contactIcon(c.icon),
                  title: c.title,
                  value: c.value,
                );
              }),
            ],
          ),
        ),
      ),
    );
  }

  IconData _contactIcon(String key) {
    // use only those icons which exist in your AppIcons
    switch (key) {
      case "phone":
        return AppIcons.featherPhone;
      case "mail":
        return AppIcons.featherMail;
      case "chat":
        return AppIcons.featherCopy; // if exists in your set
      default:
        return AppIcons.featherInfo;
    }
  }
}

// -------------------- MODELS --------------------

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
  final String icon; // phone/chat/mail
  final String title;
  final String value;

  const _ContactItem({
    required this.id,
    required this.icon,
    required this.title,
    required this.value,
  });
}
