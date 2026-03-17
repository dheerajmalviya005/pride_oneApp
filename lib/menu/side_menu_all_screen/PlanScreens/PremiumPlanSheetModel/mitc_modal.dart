import 'package:flutter/material.dart';
import 'package:flutter_html/flutter_html.dart';
import '../../../../core/constants/colors.dart';

const String MITC_HTML = """
<h2 style="text-align: center;">Details of Services</h2>

<p>
"Pride Trading Consultancy Private Limited." is a Research Analyst
having a team consisting of highly qualified analysts...
</p>

<p>
We also provide daily and weekly reports having overview...
</p>

<p>
Please keep enough space in your message inbox...
</p>

<p>
Also, the medium of our services is only SMS...
</p>

<p>
*Investment in market is subject to market risk. <br>
*Accuracy mentioned is as per past record... <br>
*Please read all disclaimer...
</p>

<h2>Most Important Terms and Conditions (MITC)</h2>

<p>1. These terms and conditions...</p>
<p>2. The fee charged by RA...</p>
<p>● 2.1. The current fee limit is Rs 1,51,000/- per annum...</p>
<p>● 2.2. The fee limit does not include statutory charges.</p>
<p>● 2.3. The fee limits do not apply to a non-individual client.</p>

<p>3. RA may charge fees in advance...</p>
<p>4. Fees to RA may be paid...</p>
<p>5. The RA is required to abide...</p>
<p>6. Any assured/guaranteed returns schemes...</p>
<p>7. The RA cannot guarantee returns...</p>
<p>8. Any investment made based on recommendations...</p>
<p>9. The SEBI registration does not guarantee performance...</p>

<h2>For any grievances:</h2>

<p><b>Step 1:</b> Contact the RA</p>

<table border="1">
<tr>
<th>Designation</th>
<th>Contact Person</th>
<th>Address</th>
<th>Contact</th>
<th>Email</th>
<th>Working Hours</th>
</tr>

<tr>
<td>Customer Care</td>
<td>Ms. Anjali</td>
<td>Vadodara, Gujarat</td>
<td>+91-9981919424</td>
<td>compliance@pridecons.com</td>
<td>Mon-Fri 10 AM – 05 PM</td>
</tr>

<tr>
<td>Compliance Officer</td>
<td>Mr. Ajay Kumar</td>
<td>Vadodara, Gujarat</td>
<td>+91-9981919424</td>
<td>compliance@pridecons.com</td>
<td>Mon-Fri 10 AM – 05 PM</td>
</tr>

<tr>
<td>Principal Officer</td>
<td>Ms. Apeksha Bansal</td>
<td>Vadodara, Gujarat</td>
<td>+91-9981919424</td>
<td>compliance@pridecons.com</td>
<td>compliance@pridecons.com</td>
<td>Mon-Fri 09 AM – 05 PM</td>
</tr>
</table>

<p>
Step 2: Lodge grievances at
<a href="http://www.scores.sebi.gov.in">www.scores.sebi.gov.in</a>
</p>

<p>
Step 3: Online Dispute Resolution at
<a href="https://smartodr.in">https://smartodr.in</a>
</p>

<p>
11. Clients must keep contact details updated.
</p>

<p>
12. The RA shall never ask for login credentials or OTPs.
</p>
""";

class MitcModal extends StatelessWidget {
  const MitcModal({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final bgColor = isDark ? AppColors.darkCard : Colors.white;
    final textColor = AppColors.text(context);
    final borderColor = isDark ? AppColors.darkBorder : const Color(0xFFD9D9D9);
    final buttonBorder = isDark
        ? AppColors.darkBorder
        : const Color(0xFFCCCCCC);

    return SafeArea(
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.9,
        builder: (_, controller) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    controller: controller,
                    child: Html(
                      data: MITC_HTML,
                      style: {
                        "body": Style(
                          margin: Margins.zero,
                          padding: HtmlPaddings.zero,
                          color: textColor,
                          backgroundColor: bgColor,
                          fontSize: FontSize(14),
                        ),
                        "p": Style(color: textColor),
                        "h1": Style(color: textColor),
                        "h2": Style(color: textColor),
                        "h3": Style(color: textColor),
                        "b": Style(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                        ),
                        "strong": Style(
                          color: textColor,
                          fontWeight: FontWeight.w700,
                        ),
                        "table": Style(
                          backgroundColor: bgColor,
                          border: Border.all(color: borderColor),
                        ),
                        "tr": Style(
                          backgroundColor: bgColor,
                          border: Border.all(color: borderColor),
                        ),
                        "th": Style(
                          color: textColor,
                          backgroundColor: isDark
                              ? AppColors.darkSurface
                              : const Color(0xFFF7F7F7),
                          border: Border.all(color: borderColor),
                          padding: HtmlPaddings.all(8),
                        ),
                        "td": Style(
                          color: textColor,
                          border: Border.all(color: borderColor),
                          padding: HtmlPaddings.all(8),
                        ),
                        "a": Style(
                          color: AppColors.primary,
                          textDecoration: TextDecoration.underline,
                        ),
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        style: OutlinedButton.styleFrom(
                          side: BorderSide(color: buttonBorder),
                        ),
                        child: Text(
                          "Disagree",
                          style: TextStyle(color: textColor),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => Navigator.pop(context, true),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                        child: const Text("Agree"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
