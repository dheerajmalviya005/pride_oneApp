import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class ContactCardScreen extends StatelessWidget {
  const ContactCardScreen({super.key});

  final String companyName = "Pride Trading Consultancy Private Limited";
  final String phone = "+91 9998138139";
  final String phoneDial = "+91 9998138139";
  final String whatsapp = "+91 9998138139";
  final String email = "compliance@pridecons.com";
  final String website = "pridecons.com";
  final String address =
      "410–411, 4th Floor, Serene Centrum,\n"
      "Near Gangotri Exotica, Gotri, Sevasi Road,\n"
      "Vadodara, Gujarat, 390021";

  Future<void> _openUrl(BuildContext context, Uri uri) async {
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Not supported on this device")),
      );
    }
  }

  Future<void> _openTel(BuildContext context) async {
    await _openUrl(context, Uri.parse("tel:$phoneDial"));
  }

  Future<void> _openWhatsApp(BuildContext context) async {
    final digits = whatsapp.replaceAll(RegExp(r"[^\d]"), "");
    final appUri = Uri.parse("whatsapp://send?phone=$digits");
    final webUri = Uri.parse("https://wa.me/$digits");

    if (await canLaunchUrl(appUri)) {
      await launchUrl(appUri, mode: LaunchMode.externalApplication);
    } else {
      await launchUrl(webUri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openMail(BuildContext context) async {
    await _openUrl(context, Uri.parse("mailto:$email"));
  }

  Future<void> _openWeb(BuildContext context) async {
    final url = website.startsWith("http") ? website : "https://$website";
    await _openUrl(context, Uri.parse(url));
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    final bool isWeb = w >= 900;
    final double sidePad = isWeb ? 20 : 14;
    final bool isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Contact Us",
      menuKey: "contact",
      child: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.fromLTRB(sidePad, 18, sidePad, 24),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWeb ? 720 : double.infinity,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _HeroCard(
                    companyName: companyName,
                    imageAsset: AppAssets.prideLog,
                  ),
                  const SizedBox(height: 16),

                  _SectionTitle(
                    title: "Quick Contact",
                    subtitle: "Tap any option below to connect instantly.",
                  ),
                  const SizedBox(height: 12),

                  _ContactRow(
                    icon: AppIcons.featherPhone,
                    title: "Telephone",
                    value: phone,
                    subtitle: "Call our support team",
                    onTap: () => _openTel(context),
                  ),
                  const SizedBox(height: 12),

                  _ContactRow(
                    icon: Icons.chat_bubble_outline_rounded,
                    title: "WhatsApp",
                    value: whatsapp,
                    subtitle: "Message us directly",
                    onTap: () => _openWhatsApp(context),
                  ),
                  const SizedBox(height: 12),

                  _ContactRow(
                    icon: AppIcons.featherMail,
                    title: "Email",
                    value: email,
                    subtitle: "Send us your query",
                    onTap: () => _openMail(context),
                  ),
                  const SizedBox(height: 12),

                  _ContactRow(
                    icon: Icons.language_rounded,
                    title: "Website",
                    value: website,
                    subtitle: "Visit our official website",
                    onTap: () => _openWeb(context),
                  ),
                  const SizedBox(height: 18),

                  _SectionTitle(
                    title: "Office Address",
                    subtitle: "Visit or write to us at our registered office.",
                  ),
                  const SizedBox(height: 12),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.card(context),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: AppColors.border(context),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(
                            isDark ? 0.22 : 0.05,
                          ),
                          blurRadius: 10,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 46,
                          height: 46,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            Icons.location_on_outlined,
                            color: AppColors.primary,
                            size: 24,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            address,
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.55,
                              color: AppColors.text(context),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  final String companyName;
  final String imageAsset;

  const _HeroCard({
    required this.companyName,
    required this.imageAsset,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: AppColors.border(context),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.24 : 0.06),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
            child: Image.asset(
              imageAsset,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                color: AppColors.card(context),
                alignment: Alignment.center,
                child: Icon(
                  Icons.image_not_supported_outlined,
                  size: 42,
                  color: AppColors.textMuted(context),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
            child: Column(
              children: [
                Text(
                  companyName,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text(context),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Get in touch with our team for support, service queries and assistance.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    height: 1.45,
                    color: AppColors.textMuted(context),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  final String subtitle;

  const _SectionTitle({
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13,
            height: 1.4,
            color: AppColors.textMuted(context),
          ),
        ),
      ],
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: AppColors.border(context),
              width: 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.18 : 0.04),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDAF17),
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 22, color: Colors.white),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w500,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: AppColors.textMuted(context),
              ),
            ],
          ),
        ),
      ),
    );
  }
}