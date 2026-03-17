import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/constants/assets.dart';
import '../../core/constants/app_icons.dart';
import '../../core/constants/colors.dart';
import '../../widgets/app_scaffold.dart';

class ContactCardScreen extends StatelessWidget {
  const ContactCardScreen({super.key});

  // same values as RN
  final String phone = "(702) 555-0122";
  final String phoneDial = "+17025550122";
  final String whatsapp = "+916783654889";
  final String email = "prideone@gmail.com";
  final String website = "www.prideone.com";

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
    final double sidePad = isWeb ? 18 : 14;

    return AppScaffold(
      title: "Contact Us",
      menuKey: "contact",
      child: SingleChildScrollView(
        physics: const ClampingScrollPhysics(),
        child: Padding(
          padding: EdgeInsets.only(
            top: 18,
            left: sidePad,
            right: sidePad,
            bottom: 18,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: isWeb ? 620 : double.infinity,
              ),
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: Colors.transparent,
                ),
                child: Column(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.asset(
                        AppAssets.prideLog,
                        width: double.infinity,
                        height: 220,
                        fit: BoxFit.cover,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const SizedBox(height: 8),

                    _ContactRow(
                      icon: AppIcons.featherPhone,
                      title: "Telephone",
                      value: phone,
                      onTap: () => _openTel(context),
                    ),
                    const SizedBox(height: 10),

                    _ContactRow(
                      icon: AppIcons.featherCopy,
                      title: "Whatsapp",
                      value: whatsapp,
                      onTap: () => _openWhatsApp(context),
                    ),
                    const SizedBox(height: 10),

                    _ContactRow(
                      icon: AppIcons.featherMail,
                      title: "Email",
                      value: email,
                      onTap: () => _openMail(context),
                    ),
                    const SizedBox(height: 10),

                    _ContactRow(
                      icon: AppIcons.featherCopy, // web safe
                      title: "Website",
                      value: website,
                      onTap: () => _openWeb(context),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final VoidCallback onTap;

  const _ContactRow({
    required this.icon,
    required this.title,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(38),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
          decoration: BoxDecoration(
            color: AppColors.card(context),
            borderRadius: BorderRadius.circular(38),
            border: Border.all(color: AppColors.border(context), width: 1),
          ),
          child: Row(
            children: [
              Container(
                width: 42,
                height: 42,
                decoration: BoxDecoration(
                  color: const Color(0xFFFDAF17),
                  borderRadius: BorderRadius.circular(30),
                ),
                alignment: Alignment.center,
                child: Icon(icon, size: 20, color: Colors.white),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text(context),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      value,
                      style: TextStyle(
                        fontSize: 16.5,
                        fontWeight: FontWeight.w400,
                        color: AppColors.textMuted(context),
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
  }
}
