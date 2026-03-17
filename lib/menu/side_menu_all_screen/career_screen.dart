import 'dart:math';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/assets.dart';
import '../../widgets/app_scaffold.dart';

class CareerScreen extends StatefulWidget {
  const CareerScreen({super.key});

  @override
  State<CareerScreen> createState() => _CareerScreenState();
}

class _CareerScreenState extends State<CareerScreen> {
  static const HERO_TITLE = "Join Our Team";
  static const HERO_SUBTITLE = "Build Your Career With Pride";
  static const HERO_TAGLINE =
      "Join a dynamic team of innovators shaping the future of financial markets. Your journey to meaningful work starts here.";

  static const HIGHLIGHTS = [
    {"icon": "zap", "label": "Fast-growing", "sublabel": "organisation"},
    {"icon": "users", "label": "Young &", "sublabel": "passionate team"},
    {"icon": "activity", "label": "Market +", "sublabel": "technology focused"},
    {"icon": "aperture", "label": "Innovative", "sublabel": "work environment"},
  ];

  static const PARAGRAPHS = [
    "Attracting and developing the best talent is always an important area of focus for Pride Trading Consultancy Pvt. Ltd. as we believe that our people are not only our greatest asset but also our biggest competitive advantage.",
    "We are an independent entity. We work for our internal and external customers' satisfaction. What drives our business today is in-depth knowledge of financial markets and technology.",
    "We are an organization of young, certified, equipped and passionate professionals who have mastered the financial markets and redefined trading patterns with their innovative approach.",
    "Working in a dynamic market makes you more swift and flexible. The economy is becoming more dynamic and liberal; working in such a competitive environment dramatically increases your ability.",
    "Careers grow best when companies are growing. You can contact us at info.prideconsultancy@gmail.com regarding your career. To make every employee's work experience exciting and enriching.",
  ];

  static const BENEFITS = [
    {
      "icon": "award",
      "title": "Competitive Salary",
      "description": "Industry-leading compensation with performance bonuses",
    },
    {
      "icon": "home",
      "title": "Flexible Work",
      "description": "Hybrid work model with remote options",
    },
    {
      "icon": "trending-up",
      "title": "Growth Path",
      "description": "Clear career progression and mentorship",
    },
    {
      "icon": "heart",
      "title": "Health First",
      "description": "Comprehensive health and wellness programs",
    },
  ];

  static const OPEN_POSITIONS = [
    {"title": "Research Analyst", "type": "Full-time", "location": "Mumbai"},
    {
      "title": "Telecaller Executive",
      "type": "Full-time",
      "location": "Remote",
    },
    {"title": "Financial Consultant", "type": "Full-time", "location": "Delhi"},
    {
      "title": "Marketing Manager",
      "type": "Full-time",
      "location": "Bangalore",
    },
  ];

  final _scrollCtrl = ScrollController();
  final _positionsKey = GlobalKey();

  // form
  final _fullName = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();
  final _role = TextEditingController();
  final _message = TextEditingController();

  String _selectedPosition = "";
  PlatformFile? _resumeFile;

  @override
  void dispose() {
    _scrollCtrl.dispose();
    _fullName.dispose();
    _email.dispose();
    _mobile.dispose();
    _role.dispose();
    _message.dispose();
    super.dispose();
  }

  IconData _iconFromName(String name) {
    switch (name) {
      case "zap":
        return AppIcons.zap;
      case "users":
        return AppIcons.users;
      case "activity":
        return AppIcons.activity;
      case "aperture":
        return AppIcons.aperture;

      case "award":
        return AppIcons.award;
      case "home":
        return AppIcons.home;
      case "trending-up":
        return AppIcons.trendingUp;
      case "heart":
        return AppIcons.heart;

      default:
        return AppIcons.briefcase;
    }
  }

  void _scrollToPositions() {
    final ctx = _positionsKey.currentContext;
    if (ctx == null) return;
    Scrollable.ensureVisible(
      ctx,
      duration: const Duration(milliseconds: 450),
      curve: Curves.easeOut,
      alignment: 0.1,
    );
  }

  Future<void> _pickResume() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ["pdf", "doc", "docx"],
      withData: false,
    );
    if (res == null || res.files.isEmpty) return;
    setState(() => _resumeFile = res.files.first);
  }

  void _selectPosition(String title) {
    setState(() {
      _selectedPosition = title;
      _role.text = title;
    });
  }

  void _submit() {
    debugPrint(
      {
        "fullName": _fullName.text.trim(),
        "email": _email.text.trim(),
        "mobile": _mobile.text.trim(),
        "role": _role.text.trim(),
        "message": _message.text.trim(),
        "resume": _resumeFile?.name,
      }.toString(),
    );

    setState(() {
      _fullName.clear();
      _email.clear();
      _mobile.clear();
      _role.clear();
      _message.clear();
      _selectedPosition = "";
      _resumeFile = null;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text("Submitted (demo).")));
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Careers",
      menuKey: "careers",
      child: SingleChildScrollView(
        controller: _scrollCtrl,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.only(bottom: 16),
        child: Column(
          children: [
            // ================= HERO (NO GRADIENT ✅) =================
            Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 22),
              decoration: BoxDecoration(
                color: AppColors.card(context),
                borderRadius: const BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                border: Border.all(
                  color: AppColors.border(context).withOpacity(0.6),
                ),
              ),
              child: LayoutBuilder(
                builder: (context, c) {
                  final isNarrow = c.maxWidth < 360;
                  final imageSize = isNarrow ? 150.0 : 120.0;

                  if (isNarrow) {
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _HeroText(onViewPositions: _scrollToPositions),
                        const SizedBox(height: 14),
                        Align(
                          alignment: Alignment.center,
                          child: _HeroImageBox(
                            size: imageSize,
                            imageUrl:
                                "https://images.unsplash.com/photo-1551836026-d5c2c5af78e4?w=800&auto=format&fit=crop",
                          ),
                        ),
                      ],
                    );
                  }

                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(
                        child: _HeroText(onViewPositions: _scrollToPositions),
                      ),
                      const SizedBox(width: 14),
                      _HeroImageBox(
                        size: imageSize,
                        imageUrl:
                            "https://images.unsplash.com/photo-1551836026-d5c2c5af78e4?w=800&auto=format&fit=crop",
                      ),
                    ],
                  );
                },
              ),
            ),

            // ================= HIGHLIGHTS =================
            const SizedBox(height: 6),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              child: _SectionHeader(
                title: "Why Choose Pride?",
                subtitle: "Experience growth in a forward-thinking environment",
              ),
            ),
            SizedBox(
              height: 120,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: HIGHLIGHTS.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final it = HIGHLIGHTS[i];
                  return _HighlightCard(
                    icon: _iconFromName(it["icon"] as String),
                    label: it["label"] as String,
                    sublabel: it["sublabel"] as String,
                  );
                },
              ),
            ),

            // ================= BENEFITS =================
            Container(
              margin: const EdgeInsets.only(top: 18),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
              color: isDark ? AppColors.darkCard : const Color(0xFFFAFBFF),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: _SectionHeader(
                          title: "Employee Benefits",
                          subtitle: "We take care of our team",
                          tight: true,
                        ),
                      ),
                      Icon(AppIcons.star, size: 20, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: 16),
                  LayoutBuilder(
                    builder: (context, c) {
                      final cols = c.maxWidth >= 520 ? 3 : 2;
                      final gap = 12.0;
                      final cardW = (c.maxWidth - (gap * (cols - 1))) / cols;

                      return Wrap(
                        spacing: gap,
                        runSpacing: gap,
                        children: BENEFITS.map((b) {
                          return SizedBox(
                            width: cardW,
                            height: 118,
                            child: _BenefitCard(
                              icon: _iconFromName(b["icon"] as String),
                              title: b["title"] as String,
                              description: b["description"] as String,
                            ),
                          );
                        }).toList(),
                      );
                    },
                  ),
                ],
              ),
            ),

            // ================= OPEN POSITIONS =================
            Padding(
              key: _positionsKey,
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: _SectionHeader(
                      title: "Open Positions",
                      subtitle: "Join our growing team",
                      tight: true,
                    ),
                  ),
                  InkWell(
                    onTap: () {},
                    child: Row(
                      children: [
                        Text(
                          "View All",
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          AppIcons.chevronRight,
                          size: 14,
                          color: AppColors.primary,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(
              height: 150,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                scrollDirection: Axis.horizontal,
                itemCount: OPEN_POSITIONS.length,
                separatorBuilder: (_, __) => const SizedBox(width: 12),
                itemBuilder: (context, i) {
                  final p = OPEN_POSITIONS[i];
                  final title = p["title"] as String;
                  final selected = _selectedPosition == title;

                  return InkWell(
                    onTap: () => _selectPosition(title),
                    borderRadius: BorderRadius.circular(18),
                    child: Container(
                      width: 180,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(
                          width: 2,
                          color: selected
                              ? AppColors.primary
                              : Colors.transparent,
                        ),
                      ),
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: selected
                                ? [AppColors.primary, AppColors.primaryAlt]
                                : isDark
                                ? [AppColors.darkSurface, AppColors.darkCard]
                                : [Colors.white, const Color(0xFFF8FAFF)],
                          ),
                        ),
                        child: _PositionCard(
                          selected: selected,
                          type: p["type"] as String,
                          title: title,
                          location: p["location"] as String,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),

            // ================= ABOUT =================
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 22, 20, 18),
              child: _AboutCard(paras: PARAGRAPHS.take(3).toList()),
            ),

            // ================= APPLY FORM =================
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
              child: _ApplyForm(
                fullName: _fullName,
                email: _email,
                mobile: _mobile,
                role: _role,
                message: _message,
                resumeName: _resumeFile?.name,
                onPickResume: _pickResume,
                onSubmit: _submit,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ============================= WIDGETS ============================= */

class _HeroText extends StatelessWidget {
  final VoidCallback onViewPositions;
  const _HeroText({required this.onViewPositions});

  @override
  Widget build(BuildContext context) {
    final isSmall = MediaQuery.of(context).size.width < 380;
    final isDark = AppColors.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFF),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.border(context).withOpacity(0.6),
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                AppIcons.briefcase,
                size: 14,
                color: AppColors.text(context),
              ),
              const SizedBox(width: 6),
              Text(
                "We're Hiring",
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                  color: AppColors.text(context),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _CareerScreenState.HERO_TITLE,
          style: TextStyle(
            fontSize: isSmall ? 24 : 28,
            fontWeight: FontWeight.w800,
            height: 1.1,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          _CareerScreenState.HERO_SUBTITLE,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _CareerScreenState.HERO_TAGLINE,
          style: TextStyle(
            fontSize: 12,
            height: 1.5,
            color: AppColors.textMuted(context),
          ),
        ),
        const SizedBox(height: 18),
        InkWell(
          onTap: onViewPositions,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFF),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: AppColors.border(context).withOpacity(0.7),
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "View Open Positions",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  Icons.arrow_forward,
                  size: 16,
                  color: AppColors.text(context),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _HeroImageBox extends StatelessWidget {
  final double size;
  final String imageUrl;
  const _HeroImageBox({required this.size, required this.imageUrl});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        width: size,
        height: size,
        child: Image.network(
          imageUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Container(
            color: isDark ? AppColors.darkSurface : const Color(0xFFF3F4F6),
            alignment: Alignment.center,
            child: Icon(
              AppIcons.briefcase,
              size: 34,
              color: AppColors.textMuted(context),
            ),
          ),
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return Container(
              color: isDark ? AppColors.darkSurface : const Color(0xFFF3F4F6),
              alignment: Alignment.center,
              child: const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool tight;
  const _SectionHeader({
    super.key,
    required this.title,
    required this.subtitle,
    this.tight = false,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: AppColors.text(context),
          ),
        ),
        SizedBox(height: tight ? 4 : 6),
        Text(
          subtitle,
          style: TextStyle(fontSize: 12, color: AppColors.textMuted(context)),
        ),
      ],
    );
  }
}

class _HighlightCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String sublabel;
  const _HighlightCard({
    required this.icon,
    required this.label,
    required this.sublabel,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      width: 135,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDark
              ? [AppColors.darkSurface, AppColors.darkCard]
              : [Colors.white, const Color(0xFFF8FAFF)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context).withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            blurRadius: 8,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(isDark ? 0.14 : 0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.15),
                  AppColors.primaryAlt.withOpacity(0.15),
                ],
              ),
            ),
            child: Icon(icon, size: 20, color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            sublabel,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
          ),
        ],
      ),
    );
  }
}

class _BenefitCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  const _BenefitCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border(context).withOpacity(0.6)),
        boxShadow: [
          BoxShadow(
            blurRadius: 6,
            offset: const Offset(0, 2),
            color: Colors.black.withOpacity(isDark ? 0.12 : 0.03),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              gradient: LinearGradient(
                colors: [
                  AppColors.primary.withOpacity(0.12),
                  AppColors.primaryAlt.withOpacity(0.12),
                ],
              ),
            ),
            child: Icon(icon, size: 18, color: AppColors.primary),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
              color: AppColors.text(context),
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: Text(
              description,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                height: 1.35,
                color: AppColors.textMuted(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PositionCard extends StatelessWidget {
  final bool selected;
  final String type;
  final String title;
  final String location;
  const _PositionCard({
    required this.selected,
    required this.type,
    required this.title,
    required this.location,
  });

  @override
  Widget build(BuildContext context) {
    final baseText = selected ? Colors.white : AppColors.text(context);
    final subText = selected
        ? Colors.white.withOpacity(0.90)
        : AppColors.textMuted(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.90),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                type,
                style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
            ),
            Icon(
              selected ? AppIcons.checkCircle : AppIcons.briefcase,
              size: 16,
              color: selected ? Colors.white : AppColors.primary,
            ),
          ],
        ),
        const SizedBox(height: 10),
        Text(
          title,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
            color: baseText,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(AppIcons.mapPin, size: 12, color: subText),
            const SizedBox(width: 4),
            Expanded(
              child: Text(
                location,
                style: TextStyle(fontSize: 11, color: subText),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const Spacer(),
        Text(
          selected ? "Selected" : "Tap to apply",
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: selected ? Colors.white : AppColors.primary,
          ),
        ),
      ],
    );
  }
}

class _AboutCard extends StatelessWidget {
  final List<String> paras;
  const _AboutCard({required this.paras});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 380,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Image.network(
              "https://images.unsplash.com/photo-1552664730-d307ca884978?w=800&auto=format&fit=crop",
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                color: isDark ? AppColors.darkSurface : const Color(0xFFF3F4F6),
                alignment: Alignment.center,
                child: Icon(
                  AppIcons.briefcase,
                  size: 34,
                  color: AppColors.textMuted(context),
                ),
              ),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: isDark
                      ? const LinearGradient(
                          colors: [
                            Color.fromRGBO(18, 18, 18, 0.95),
                            Color.fromRGBO(10, 10, 10, 0.98),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        )
                      : const LinearGradient(
                          colors: [
                            Color.fromRGBO(255, 255, 255, 0.95),
                            Color.fromRGBO(255, 255, 255, 0.98),
                          ],
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                        ),
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(20),
                    topRight: Radius.circular(20),
                  ),
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Our Culture",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "Where innovation meets passion",
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                    const SizedBox(height: 10),
                    ...paras.map((p) => _AboutBullet(text: p)).toList(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AboutBullet extends StatelessWidget {
  final String text;
  const _AboutBullet({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.20),
              borderRadius: BorderRadius.circular(9),
            ),
            child: Icon(AppIcons.check, size: 10, color: AppColors.primary),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 11,
                height: 1.45,
                color: AppColors.text(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplyForm extends StatelessWidget {
  final TextEditingController fullName;
  final TextEditingController email;
  final TextEditingController mobile;
  final TextEditingController role;
  final TextEditingController message;

  final String? resumeName;
  final VoidCallback onPickResume;
  final VoidCallback onSubmit;

  const _ApplyForm({
    required this.fullName,
    required this.email,
    required this.mobile,
    required this.role,
    required this.message,
    required this.resumeName,
    required this.onPickResume,
    required this.onSubmit,
  });

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final maxW = min(420.0, w);
    final isDark = AppColors.isDark(context);

    return Center(
      child: Container(
        width: maxW,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isDark
                ? [AppColors.darkSurface, AppColors.darkCard]
                : [Colors.white, const Color(0xFFF8FAFF)],
          ),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: AppColors.border(context).withOpacity(0.7)),
          boxShadow: [
            BoxShadow(
              blurRadius: 18,
              offset: const Offset(0, 8),
              color: Colors.black.withOpacity(isDark ? 0.16 : 0.08),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Apply Now",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.text(context),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              "Share your details and we'll contact you for matching opportunities",
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textMuted(context),
              ),
            ),
            const SizedBox(height: 18),

            _FloatingField(
              label: "Full Name",
              icon: AppIcons.user,
              controller: fullName,
              hint: "John Doe",
            ),
            const SizedBox(height: 10),
            _FloatingField(
              label: "Email Address",
              icon: AppIcons.mail,
              controller: email,
              hint: "john@example.com",
              keyboardType: TextInputType.emailAddress,
            ),
            const SizedBox(height: 10),
            _FloatingField(
              label: "Mobile Number",
              icon: AppIcons.phone,
              controller: mobile,
              hint: "9876543210",
              keyboardType: TextInputType.phone,
            ),
            const SizedBox(height: 10),
            _FloatingField(
              label: "Preferred Role",
              icon: AppIcons.target,
              controller: role,
              hint: "Select or type",
            ),
            const SizedBox(height: 12),

            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkSurface : const Color(0xFFFAFAFA),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: AppColors.border(context).withOpacity(0.7),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(
                        AppIcons.messageCircle,
                        size: 14,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        "Cover Letter / Message".toUpperCase(),
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.8,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: message,
                    minLines: 4,
                    maxLines: 6,
                    style: TextStyle(color: AppColors.text(context)),
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText:
                          "Tell us about your experience, skills, and why you want to join Pride...",
                      hintStyle: TextStyle(
                        color: AppColors.textMuted(context),
                        fontSize: 13,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 16),

            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: onPickResume,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.10),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: AppColors.primary.withOpacity(0.30),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            AppIcons.paperclip,
                            size: 16,
                            color: AppColors.primary,
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              resumeName != null
                                  ? "Change Resume"
                                  : "Attach Resume",
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: AppColors.primary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: onSubmit,
                    borderRadius: BorderRadius.circular(14),
                    child: Container(
                      height: 44,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: const [
                          Text(
                            "Submit",
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                          SizedBox(width: 6),
                          Icon(
                            Icons.arrow_forward,
                            size: 16,
                            color: Colors.white,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            if (resumeName != null) ...[
              const SizedBox(height: 10),
              Text(
                "Attached: $resumeName",
                style: TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted(context),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _FloatingField extends StatefulWidget {
  final String label;
  final IconData icon;
  final TextEditingController controller;
  final String hint;
  final TextInputType? keyboardType;

  const _FloatingField({
    required this.label,
    required this.icon,
    required this.controller,
    required this.hint,
    this.keyboardType,
  });

  @override
  State<_FloatingField> createState() => _FloatingFieldState();
}

class _FloatingFieldState extends State<_FloatingField> {
  bool focused = false;
  late final FocusNode _node;

  @override
  void initState() {
    super.initState();
    _node = FocusNode();
    _node.addListener(() {
      if (!mounted) return;
      setState(() => focused = _node.hasFocus);
    });
  }

  @override
  void dispose() {
    _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: focused
            ? AppColors.card(context)
            : (isDark ? AppColors.darkSurface : const Color(0xFFFAFAFA)),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: focused
              ? AppColors.primary
              : AppColors.border(context).withOpacity(0.7),
        ),
        boxShadow: focused
            ? [
                BoxShadow(
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                  color: AppColors.primary.withOpacity(0.12),
                ),
              ]
            : [],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                widget.icon,
                size: 14,
                color: focused
                    ? AppColors.primary
                    : AppColors.textMuted(context),
              ),
              const SizedBox(width: 6),
              Text(
                widget.label.toUpperCase(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 0.8,
                  color: focused
                      ? AppColors.primary
                      : AppColors.textMuted(context),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          TextField(
            focusNode: _node,
            controller: widget.controller,
            keyboardType: widget.keyboardType,
            style: TextStyle(color: AppColors.text(context)),
            decoration: InputDecoration(
              isDense: true,
              border: InputBorder.none,
              hintText: widget.hint,
              hintStyle: TextStyle(color: AppColors.textMuted(context)),
            ),
          ),
        ],
      ),
    );
  }
}
