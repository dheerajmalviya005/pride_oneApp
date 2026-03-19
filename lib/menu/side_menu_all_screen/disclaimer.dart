import 'dart:math';
import 'package:flutter/material.dart';

import '../../core/constants/colors.dart';
import '../../core/constants/app_icons.dart';
import '../../widgets/app_scaffold.dart';

class DisclaimerScreen extends StatelessWidget {
  const DisclaimerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final maxW = min(520.0, MediaQuery.of(context).size.width);
    final isDark = AppColors.isDark(context);

    return AppScaffold(
      title: "Disclaimer",
      menuKey: "disclaimer",
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 24),
          child: Center(
            child: SizedBox(
              width: maxW,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // ================= HERO =================
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 16,
                    ),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [AppColors.primary, AppColors.primaryAlt],
                        begin: Alignment.centerLeft,
                        end: Alignment.centerRight,
                      ),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: isDark
                            ? Colors.white.withOpacity(0.14)
                            : Colors.white.withOpacity(0.35),
                      ),
                      boxShadow: [
                        BoxShadow(
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                          color: Colors.black.withOpacity(isDark ? 0.28 : 0.16),
                        ),
                      ],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(
                            color: Colors.black.withOpacity(0.18),
                            borderRadius: BorderRadius.circular(22),
                          ),
                          alignment: Alignment.center,
                          child: Icon(
                            AppIcons.alertCircle,
                            size: 22,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Important Information",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w900,
                                  color: AppColors.lightText,
                                ),
                              ),
                              const SizedBox(height: 4),
                              RichText(
                                text: TextSpan(
                                  style: TextStyle(
                                    fontSize: 11,
                                    height: 1.35,
                                    color: AppColors.lightTextMuted,
                                  ),
                                  children: [
                                    const TextSpan(
                                      text:
                                          "Please read this important information carefully before using ",
                                    ),
                                    TextSpan(
                                      text: "www.pridecons.com",
                                      style: TextStyle(
                                        fontWeight: FontWeight.w800,
                                        color: AppColors.lightText,
                                      ),
                                    ),
                                    const TextSpan(
                                      text:
                                          ". Your continued use implies acceptance of these terms.",
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 10),

                  // ================= TAGS =================
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: const [
                      _TagChip(text: "High Risk", active: true),
                      _TagChip(text: "No Advice"),
                      _TagChip(text: "Jurisdiction"),
                      _TagChip(text: "User Agreement"),
                    ],
                  ),

                  const SizedBox(height: 10),

                  // ================= INFO STRIP =================
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2A2412)
                          : const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF5C4B17)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(top: 1),
                          child: Icon(
                            AppIcons.info,
                            size: 14,
                            color: AppColors.primary,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            "High Risk Warning: Please scroll through and read the complete disclaimer before confirming.",
                            style: TextStyle(
                              fontSize: 11,
                              height: 1.35,
                              color: AppColors.text(context),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 12),

                  // ================= SUMMARY TABLE CARD =================
                  const _Card(child: _SummaryAtGlance()),

                  // ================= COMPLETE DISCLAIMER =================
                  const _Card(
                    header: _SectionHeader(
                      title: "Complete Disclaimer",
                      chipIcon: AppIcons.fileText,
                      chipText: "42 Points",
                      chipBg: Color(0xFFFEF3C7),
                      chipFg: AppColors.primary,
                    ),
                    child: _DetailedDisclaimerList(),
                  ),

                  // ================= FINAL NOTE =================
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF2A2412)
                          : const Color(0xFFFFFBEB),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark
                            ? const Color(0xFF5C4B17)
                            : const Color(0xFFFDE68A),
                      ),
                    ),
                    child: RichText(
                      textAlign: TextAlign.center,
                      text: TextSpan(
                        style: TextStyle(
                          fontSize: 11,
                          height: 1.35,
                          color: AppColors.text(context),
                        ),
                        children: [
                          const TextSpan(
                            text: "Any surfing and reading of the information on ",
                          ),
                          TextSpan(
                            text: "www.pridecons.com",
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              color: AppColors.text(context),
                            ),
                          ),
                          const TextSpan(
                            text:
                                " is deemed to be acceptance of this disclaimer.",
                          ),
                        ],
                      ),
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

/* ============================== COMPONENTS ============================== */

class _TagChip extends StatelessWidget {
  final String text;
  final bool active;
  const _TagChip({required this.text, this.active = false});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bg = active
        ? AppColors.primary
        : (isDark ? AppColors.darkSurface : const Color(0xFFFFFBEB));
    final bd = active ? AppColors.primary : AppColors.border(context);
    final fg = active ? AppColors.white : AppColors.textMuted(context);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: bd.withOpacity(active ? 1 : 0.6)),
      ),
      child: Text(
        text,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700, color: fg),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Widget? header;
  final Widget child;
  const _Card({this.header, required this.child});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      decoration: BoxDecoration(
        color: AppColors.card(context),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.border(context).withOpacity(0.85)),
        boxShadow: [
          BoxShadow(
            blurRadius: 7,
            offset: const Offset(0, 3),
            color: Colors.black.withOpacity(isDark ? 0.16 : 0.04),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (header != null) ...[header!, const SizedBox(height: 10)],
          child,
        ],
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;
  final IconData? chipIcon;
  final String? chipText;
  final Color? chipBg;
  final Color? chipFg;

  const _SectionHeader({
    required this.title,
    this.chipIcon,
    this.chipText,
    this.chipBg,
    this.chipFg,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final resolvedChipBg =
        chipBg ?? (isDark ? AppColors.darkSurface : const Color(0xFFFEF3C7));
    final resolvedChipFg = chipFg ?? AppColors.primary;

    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w800,
              color: AppColors.text(context).withOpacity(0.92),
            ),
          ),
        ),
        if (chipText != null && chipIcon != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: resolvedChipBg,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                Icon(chipIcon, size: 12, color: resolvedChipFg),
                const SizedBox(width: 6),
                Text(
                  chipText!,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: resolvedChipFg,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _SummaryAtGlance extends StatelessWidget {
  const _SummaryAtGlance();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Summary at a Glance",
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: AppColors.text(context),
          ),
        ),
        const SizedBox(height: 4),
        Text(
          "High-level view of the most important disclaimers.",
          style: TextStyle(fontSize: 11, color: AppColors.textMuted(context)),
        ),
        const SizedBox(height: 10),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.border(context)),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: const [
              _TableRow(isHeader: true, left: "Aspect", right: "Key Note"),
              _TableRow(
                left: "Information",
                right:
                    "Believed to be reliable, but no guarantee of accuracy or completeness. Use at your own risk.",
              ),
              _TableRow(
                left: "Market Risk",
                right:
                    "Investments in equity & commodities are inherently risky. Loss of capital possible.",
              ),
              _TableRow(
                left: "No Advice",
                right:
                    "Content is for educational & informational use only. Not a recommendation or investment advice.",
              ),
              _TableRow(
                isLast: true,
                left: "Jurisdiction",
                right:
                    "Subject only to jurisdiction of courts at Indore, India. Intended specifically for users in India.",
                strongRight: true,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TableRow extends StatelessWidget {
  final bool isHeader;
  final bool isLast;
  final bool strongRight;
  final String left;
  final String right;

  const _TableRow({
    this.isHeader = false,
    this.isLast = false,
    this.strongRight = false,
    required this.left,
    required this.right,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bg = isHeader
        ? (isDark ? AppColors.darkSurface : const Color(0xFFF3F4F6))
        : isLast
            ? (isDark ? const Color(0xFF2A2412) : const Color(0xFFFFF7ED))
            : AppColors.card(context);

    final borderColor = AppColors.border(context);

    return Container(
      decoration: BoxDecoration(
        color: bg,
        border: Border(
          bottom: BorderSide(
            color: isLast ? Colors.transparent : borderColor,
            width: 1,
          ),
        ),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 11,
            child: Text(
              left,
              style: TextStyle(
                fontSize: isHeader ? 10 : 11,
                fontWeight: FontWeight.w800,
                letterSpacing: isHeader ? 0.6 : 0,
                color: AppColors.text(context),
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 19,
            child: Text(
              right,
              style: TextStyle(
                fontSize: 11,
                height: 1.35,
                fontWeight: strongRight ? FontWeight.w800 : FontWeight.w600,
                color: strongRight
                    ? AppColors.text(context)
                    : AppColors.textMuted(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ============================== DETAILED DISCLAIMER ============================== */

class _DisclaimerItem {
  final String number;
  final String title;
  final String body;

  const _DisclaimerItem({
    required this.number,
    required this.title,
    required this.body,
  });
}

class _DetailedDisclaimerList extends StatelessWidget {
  const _DetailedDisclaimerList();

  static const List<_DisclaimerItem> items = [
    _DisclaimerItem(
      number: "#01",
      title: "Reliability of Information",
      body:
          "The information and views in this website (www.pridecons.com) & all the services and reports that we provide are believed to be reliable, but we do not accept any responsibility (or liability) for errors of fact or opinion. Users have the right to choose the product/s that suits them/ their profile.",
    ),
    _DisclaimerItem(
      number: "#02",
      title: "Investment Risks",
      body:
          "Investment in equity and commodity markets has its own risks. Sincere efforts have been made to present the right investment perspective. The information contained herein is based on analysis and on sources that we consider reliable. We, however, do not vouch for the accuracy or the completeness thereof. This material is for personal information and we are not responsible for any loss incurred due to it & take no responsibility whatsoever for any financial profits or loss which may arise from the recommendations above.",
    ),
    _DisclaimerItem(
      number: "#03",
      title: "No Offer to Buy/Sell",
      body:
          "Pride Trading Consultancy Pvt. Ltd. does not purport to be an invitation or an offer to buy or sell any financial instrument. Analyst(s) or any person related to Pride Trading Consultancy Pvt. Ltd. might be holding positions in the stocks recommended.",
    ),
    _DisclaimerItem(
      number: "#04",
      title: "Information Sharing Restrictions",
      body:
          "Our clients (Paid or Unpaid), any third party or anyone else have no rights to forward or share our calls or SMS or reports or any Information provided by us to/with anyone which is received directly or indirectly by them. If found so then Serious Legal Actions can be taken.",
    ),
    _DisclaimerItem(
      number: "#05",
      title: "User Agreement",
      body:
          "By accessing www.pridecons.com you have read, understood and agree to be legally bound by the terms of the following disclaimer and user agreement.",
    ),
    _DisclaimerItem(
      number: "#06",
      title: "Accuracy Disclaimer",
      body:
          "www.pridecons.com has taken due care and caution in compilation of data for its web site. The views and investment tips expressed by investment research on www.pridecons.com are their own, and not that of the website or its management. www.pridecons.com advises users to check with certified research before taking any investment decision. However, www.pridecons.com does not guarantee the accuracy, adequacy or completeness of any information and is not responsible for any errors or omissions or for the results obtained from the use of such information.",
    ),
    _DisclaimerItem(
      number: "#07",
      title: "No Financial Liability",
      body:
          "www.pridecons.com especially states that it has no financial liability whatsoever to any user on account of the use of information provided in its website. You and not Pride Trading Consultancy Pvt. Ltd. assume the entire cost and risk of any trading you choose to undertake.",
    ),
    _DisclaimerItem(
      number: "#08",
      title: "Third Party Content",
      body:
          "www.pridecons.com is not responsible for any errors, omissions, representations or any links on any of our pages. www.pridecons.com does not endorse any advertisers on our web pages. Please verify the veracity of all information on your own before undertaking any alliance. This website contains articles contributed by several individuals. The views are exclusively their own and do not necessarily represent the views of the website or its management.",
    ),
    _DisclaimerItem(
      number: "#09",
      title: "External Links",
      body:
          "The linked sites are not under our control and we are not responsible for the contents of any linked site or any link contained in a linked site, or any changes or updates to such sites. www.pridecons.com is providing these links to you only as a convenience, and the inclusion of any link does not imply endorsement by us of the site.",
    ),
    _DisclaimerItem(
      number: "#10",
      title: "Information Updates",
      body:
          "The information on this website is updated from time to time. www.pridecons.com however excludes any warranties (whether expressed or implied), as to the quality, accuracy, efficacy, completeness, performance, fitness or any of the contents of the website, including (but not limited to) any comments, feedback and advertisements contained within the Site.",
    ),
    _DisclaimerItem(
      number: "#11",
      title: "User Submitted Content",
      body:
          "This website contains material in the form of inputs submitted by users and www.pridecons.com accepts no responsibility for the content or accuracy of such content nor does www.pridecons.com make any representations by virtue of the contents of this website in respect of the existence or availability of any goods and services advertised in the contributory sections.",
    ),
    _DisclaimerItem(
      number: "#12",
      title: "Virus Protection",
      body:
          "www.pridecons.com makes no warranty that the contents of the website are free from infection by viruses or anything else which has contaminating or destructive properties and shall have no liability in respect thereof.",
    ),
    _DisclaimerItem(
      number: "#13",
      title: "Advertising Material",
      body:
          "Part of this website contains advertising and other material submitted to us by third parties. Kindly note that those advertisers are responsible for ensuring that material submitted for inclusion on the website complies with all legal requirements. Although acceptance of advertisements on the website is subject to our terms and conditions which are available on request, we do not accept liability in respect of any advertisements.",
    ),
    _DisclaimerItem(
      number: "#14",
      title: "Technical Risks",
      body:
          "There are risks associated with utilizing internet and short messaging system (SMS) based information and research dissemination services. Subscribers are advised to understand that the services can fail due to failure of hardware, software, and Internet connection.",
    ),
    _DisclaimerItem(
      number: "#15",
      title: "SMS Delivery",
      body:
          "While we ensure that the messages are delivered in time to the subscribers Mobile Network, the delivery of these messages to the customer's mobile phone/handset is the responsibility of the customer's Mobile Network. SMS may be delayed and/or not delivered to the customer's mobile phone/handset on certain days, owing to technical reasons and www.pridecons.com cannot be held responsible for the same.",
    ),
    _DisclaimerItem(
      number: "#16",
      title: "Jurisdiction",
      body:
          "www.pridecons.com hereby expressly disclaims any implied warranties imputed by the laws of any jurisdiction. We consider ourselves and intend to be subject to the jurisdiction only of the court of Indore in India. If you don't agree with any of our disclaimers above please do not read the material on any of our pages.",
    ),
    _DisclaimerItem(
      number: "#17",
      title: "Geographical Scope",
      body:
          "This site is specifically for users in the territory of India. Although the access to users outside India is not denied, www.pridecons.com shall have no legal liabilities whatsoever in any laws of any jurisdiction other than India. We reserve the right to make changes to our site and these disclaimers, terms, and conditions at any time.",
    ),
    _DisclaimerItem(
      number: "#18",
      title: "Trading Risks",
      body:
          "Stock trading is inherently risky and you agree to assume complete and full responsibility for the outcomes of all trading decisions that you make, including but not limited to loss of capital. None of the stock trading calls made by www.pridecons.com should be construed as an offer to buy or sell securities, nor advice to do so.",
    ),
    _DisclaimerItem(
      number: "#19",
      title: "Information Purpose Only",
      body:
          "All comments and posts made by www.pridecons.com and employees/owners are for information purposes only and under no circumstances should be used for actual trading. Under no circumstances should any person at this site make trading decisions based solely on the information discussed herein.",
    ),
    _DisclaimerItem(
      number: "#20",
      title: "Not Financial Advice",
      body:
          "We are not a qualified financial advisor and you should not construe any information discussed herein to constitute investment advice, it is informational in nature. You should consult a qualified broker or other financial advisor prior to making any actual investment or trading decisions.",
    ),
    _DisclaimerItem(
      number: "#21",
      title: "Educational Purpose",
      body:
          "You agree to not make actual stock trades based on comments on the site, nor on any techniques presented nor discussed in this site or any other form of information presentation. All information is for educational and informational use only. You agree to consult with a registered investment advisor, which we are not, prior to making any trading decision of any kind.",
    ),
    _DisclaimerItem(
      number: "#22",
      title: "Simulated Results",
      body:
          "Hypothetical or simulated performance results have certain inherent limitations. Unlike an actual performance record, simulated results do not represent actual trading. No representation whatsoever is being made that any account will or is likely to achieve profits or losses similar to those shown.",
    ),
    _DisclaimerItem(
      number: "#23",
      title: "Client Responsibility",
      body:
          "Profit and loss which is the result of the trading and investment will be totally borne by the client. Subscription fees once paid is Non Refundable.",
    ),
    _DisclaimerItem(
      number: "#24",
      title: "Chat Room Disclaimer",
      body:
          "www.pridecons.com operates a real time chat room intended to provide a private forum for users to exchange information and to discuss various investing techniques. You agree, by accessing this, www.pridecons.com bears no liability for any postings on the website. We reserve the right to deny service to anyone.",
    ),
    _DisclaimerItem(
      number: "#25",
      title: "Investment Decisions",
      body:
          "You, and not www.pridecons.com, assume the entire cost and risk of any trading you choose to undertake. You are solely responsible for making your own investment decisions. If you choose to engage in such transactions with or without seeking advice from a licensed and qualified financial advisor or entity, then such decision and any consequences flowing there from are your sole responsibility.",
    ),
    _DisclaimerItem(
      number: "#26",
      title: "Investment Guide",
      body:
          "The information and commentaries are not meant to be an endorsement or offering of any stock purchase. They are meant to be a guide only, which must be tempered by the investment experience and independent decision making process of the subscriber.",
    ),
    _DisclaimerItem(
      number: "#27",
      title: "No Liability",
      body:
          "www.pridecons.com or any employees are in no way liable for the use of the information by any individual/entity in investing or trading in investment vehicles utilizing the principles disclosed herein. www.pridecons.com or any of its employees do not represent themselves as acting in the position of an investment advisor or investment manager for the use of the information in this service.",
    ),
    _DisclaimerItem(
      number: "#28",
      title: "No Offer",
      body:
          "The materials and information in and provided by this site are not and should not be construed as an offer to buy or sell any of the securities named in materials, services, or on-line postings.",
    ),
    _DisclaimerItem(
      number: "#29",
      title: "Research Resource",
      body:
          "We encourage all investors to use the information on the site as a resource only to further their own research on all featured companies, stocks, sectors, markets and information presented on the site. Nothing published on this site should be considered as investment advice.",
    ),
    _DisclaimerItem(
      number: "#30",
      title: "Accuracy Disclaimer (Research)",
      body:
          "www.pridecons.com, its management, its associate companies and/or their employees take no responsibility for the veracity, validity and the correctness of the research recommendations or other information or research. Although we attempt to research thoroughly on information provided herein, there are no guarantees in accuracy.",
    ),
    _DisclaimerItem(
      number: "#31",
      title: "Information Sources",
      body:
          "The information presented on the site has been gathered from various sources believed to be providing correct information. www.pridecons.com, group, companies, associates and/or employees are not responsible for errors, inaccuracies if any in the content provided on the site.",
    ),
    _DisclaimerItem(
      number: "#32",
      title: "Market Predictions",
      body:
          "Any prediction made on the direction of the stock/commodity market or on the direction of individual stocks/commodity may prove to be incorrect. Users/visitors are expected to refer to other investment resources to verify the accuracy of the data posted on this site on their own.",
    ),
    _DisclaimerItem(
      number: "#33",
      title: "Content Reliability",
      body:
          "www.pridecons.com does not represent or endorse the accuracy or reliability of any of the information, conversation, or content contained on, distributed through, or linked, downloaded or accessed from any of the services contained on this website (hereinafter, the \"Service\"), nor the quality of any products, information or other materials displayed, purchased, or obtained by you as a result of any other information or offer by or in connection with the Service.",
    ),
    _DisclaimerItem(
      number: "#34",
      title: "Not Investment Advice (License)",
      body:
          "Neither www.pridecons.com nor its principals, agents, associates or employees, are licensed to provide investment advice. No materials in www.pridecons.com, either on behalf of www.pridecons.com or any site host, or any participant in www.pridecons.com or any of its associated sites should be taken as investment advice directly, indirectly, implicitly, or in any manner whatsoever.",
    ),
    _DisclaimerItem(
      number: "#35",
      title: "Trading Basis",
      body:
          "This includes but not limited to trading of stocks on a short term or long term basis, or trading of any financial instruments whatsoever. Past Performance Is NOT an Indicator of Future Returns.",
    ),
    _DisclaimerItem(
      number: "#36",
      title: "Analyst Commentary",
      body:
          "All the analyst commentary provided on www.pridecons.com is provided for information purposes only. This information is NOT a recommendation or solicitation to buy or sell any securities. Your use of this and all information contained on www.pridecons.com is governed by these Terms and Conditions of Use.",
    ),
    _DisclaimerItem(
      number: "#37",
      title: "Information Reliability (Research)",
      body:
          "This material is based upon information that we consider reliable, but we do not represent that is complete, and that it should be relied upon, as such. You should not rely solely on the Information in making any investment. Rather, you should use the Information only as a starting point for doing additional and independent research in order to allow you to form your own opinion regarding investments.",
    ),
    _DisclaimerItem(
      number: "#38",
      title: "Risk Acknowledgement",
      body:
          "By using www.pridecons.com including any software and content contained therein, you agree that use of the Service is entirely at your own risk. www.pridecons.com is not a registered investment advisor or a broker dealer.",
    ),
    _DisclaimerItem(
      number: "#39",
      title: "High Risk Warning",
      body:
          "You understand and acknowledge that there is a very high risk involved in trading securities/commodities. Past results of any trader published on this website are not an indicator of future returns by that trader, and are not an indicator of future returns which will be realized by you.",
    ),
    _DisclaimerItem(
      number: "#40",
      title: "Public Conversation",
      body:
          "Any information, opinions, advice or offers posted by any person or entity logged in to www.pridecons.com or any of its associated sites is to be construed as public conversation only. www.pridecons.com makes no warranties and gives no assurances regarding the truth, timeliness, reliability, or good faith of any material posted on www.pridecons.com.",
    ),
    _DisclaimerItem(
      number: "#41",
      title: "No Profit Guarantee",
      body:
          "www.pridecons.com does not warranties that trading methods or systems presented in their services or the information herein, or obtained from advertisers or members will result in profits or losses.",
    ),
    _DisclaimerItem(
      number: "#42",
      title: "Final Acceptance",
      body:
          "Any surfing and reading of the information is the acceptance of this disclaimer.",
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "Please review all points carefully before continuing.",
          style: TextStyle(
            fontSize: 11,
            color: AppColors.textMuted(context),
            height: 1.4,
          ),
        ),
        const SizedBox(height: 12),
        ...List.generate(items.length, (index) {
          final item = items[index];
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkSurface.withOpacity(0.55)
                  : const Color(0xFFFFFBEB),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: AppColors.border(context).withOpacity(0.9),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 46,
                  height: 28,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    item.number,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w900,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.title,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w800,
                          color: AppColors.text(context),
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        item.body,
                        style: TextStyle(
                          fontSize: 11,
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
        }),
      ],
    );
  }
}