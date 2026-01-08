// lib/screens/investor_charter/investor_charter_screen.dart
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class InvestorCharterScreen extends StatelessWidget {
  const InvestorCharterScreen({super.key});

  // same as RN data
  static const List<Map<String, dynamic>> investorCharterData = [
    {
      "id": "A",
      "title": "Vision and Mission Statements for Investors",
      "sections": [
        {
          "subtitle": "Vision :",
          "content":
              "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do",
        },
        {
          "subtitle": "Mission :",
          "content":
              "Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do",
        },
      ],
    },
    {
      "id": "B",
      "title":
          "Details of Business Transacted by the Research Analyst with respect to the Investors",
      "bullets": [
        "Lorem ipsum dolor sit amet",
        "Lorem ipsum dolor sit amet",
        "Lorem ipsum dolor sit amet",
        "Lorem ipsum dolor sit amet",
      ],
    },
    {
      "id": "C",
      "title":
          "Details of Services Provided to Investors (No Indicative Timelines)",
      "sections": [
        {
          "subtitle": "Onboarding of Clients :",
          "bullets": [
            "Lorem ipsum dolor sit amet",
            "Lorem ipsum dolor sit amet",
          ],
        },
        {
          "subtitle": "Disclosure to Clients :",
          "bullets": [
            "Lorem ipsum dolor sit amet",
            "Lorem ipsum dolor sit amet",
          ],
        },
      ],
    },
    {
      "id": "D",
      "title":
          "Expectations from the Investors (Responsibilities of Investors)",
      "sections": [
        {
          "subtitle": "Do’s :",
          "bullets": [
            "Lorem ipsum dolor sit amet",
            "Lorem ipsum dolor sit amet",
            "Lorem ipsum dolor sit amet",
            "Lorem ipsum dolor sit amet",
          ],
        },
      ],
      "link": "https://www.lorem.ipsum.com",
    },
  ];

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: "Investor Charter",
      menuKey: "investor_charter",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(15, 0, 15, 70),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: investorCharterData.map((section) {
              final String id = (section["id"] ?? "").toString();
              final String title = (section["title"] ?? "").toString();
              final List<dynamic>? sections =
                  section["sections"] as List<dynamic>?;
              final List<dynamic>? bullets =
                  section["bullets"] as List<dynamic>?;
              final String? link = section["link"]?.toString();

              return Padding(
                padding: const EdgeInsets.only(bottom: 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // A. Title
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: "$id. ",
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primary, // ✅ theme
                            ),
                          ),
                          TextSpan(
                            text: title,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context), // ✅ theme
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Sections
                    if (sections != null)
                      ...sections.map((sec) {
                        final Map<String, dynamic> s =
                            Map<String, dynamic>.from(sec);
                        final String? subtitle = s["subtitle"]?.toString();
                        final String? content = s["content"]?.toString();
                        final List<dynamic>? secBullets =
                            s["bullets"] as List<dynamic>?;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (subtitle != null && subtitle.isNotEmpty)
                                Text(
                                  subtitle,
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.text(context), // ✅ theme
                                  ),
                                ),
                              if (content != null && content.isNotEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    content,
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      color: AppColors.textMuted(
                                        context,
                                      ), // ✅ theme
                                    ),
                                  ),
                                ),
                              if (secBullets != null)
                                ...secBullets.map(
                                  (b) => _BulletText(text: b.toString()),
                                ),
                            ],
                          ),
                        );
                      }),

                    // Top-level bullets
                    if (bullets != null)
                      ...bullets.map((b) => _BulletText(text: b.toString())),

                    // Link
                    if (link != null && link.isNotEmpty)
                      _LinkBullet(
                        link: link,
                        icon: Icons.open_in_new_rounded, // ✅ safe
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Bullet widget (• text)
// ------------------------------------------------------------
class _BulletText extends StatelessWidget {
  final String text;
  const _BulletText({required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 15, bottom: 4, top: 2),
      child: Text(
        "• $text",
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w400,
          color: AppColors.textMuted(context), // ✅ theme
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// Link bullet (opens real URL)
// ------------------------------------------------------------
class _LinkBullet extends StatelessWidget {
  final String link;
  final IconData icon;

  const _LinkBullet({required this.link, required this.icon});

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(link);
    if (uri == null) return;

    final ok = await canLaunchUrl(uri);
    if (!ok) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Cannot open link")));
      return;
    }
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  @override
  Widget build(BuildContext context) {
    final linkColor = AppColors.primary;

    return Padding(
      padding: const EdgeInsets.only(left: 15, bottom: 4, top: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => _open(context),
          borderRadius: BorderRadius.circular(10),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  "• ",
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: linkColor,
                  ),
                ),
                Icon(icon, size: 16, color: linkColor),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    link,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: linkColor,
                      decoration: TextDecoration.underline,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
