import 'package:flutter/material.dart';
import '../../../../core/constants/colors.dart';
import '../../../../core/constants/assets.dart';

class KycCompletedView extends StatefulWidget {
  final String title;
  final String subtitle;
  final VoidCallback? onViewTap;

  const KycCompletedView({
    super.key,
    this.title = "KYC Completed",
    this.subtitle =
        "Your identity verification has been completed successfully.",
    this.onViewTap,
  });

  @override
  State<KycCompletedView> createState() => _KycCompletedViewState();
}

class _KycCompletedViewState extends State<KycCompletedView>
    with TickerProviderStateMixin {
  late final AnimationController _floatCtrl;
  late final AnimationController _pulseCtrl;
  late final Animation<double> _floatAnim;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();

    _floatCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    )..repeat(reverse: true);

    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..repeat(reverse: true);

    _floatAnim = Tween<double>(
      begin: -6,
      end: 6,
    ).animate(CurvedAnimation(parent: _floatCtrl, curve: Curves.easeInOut));

    _pulseAnim = Tween<double>(
      begin: 0.96,
      end: 1.04,
    ).animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
  }

  @override
  void dispose() {
    _floatCtrl.dispose();
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final text = AppColors.text(context);
    final sub = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);
    final isDark = AppColors.isDark(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: card,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.green.withOpacity(0.25), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(isDark ? 0.10 : 0.12),
            blurRadius: 28,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Column(
        children: [
          const SizedBox(height: 10),

          AnimatedBuilder(
            animation: Listenable.merge([_floatCtrl, _pulseCtrl]),
            builder: (_, __) {
              return Transform.translate(
                offset: Offset(0, _floatAnim.value),
                child: Transform.scale(
                  scale: _pulseAnim.value,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      Container(
                        width: 150,
                        height: 150,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              Colors.green.withOpacity(0.20),
                              Colors.green.withOpacity(0.04),
                            ],
                          ),
                        ),
                      ),
                      Container(
                        width: 116,
                        height: 116,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isDark
                              ? const Color(0xFF132218)
                              : const Color(0xFFEFFAF2),
                          border: Border.all(
                            color: Colors.green.withOpacity(0.22),
                            width: 1.4,
                          ),
                        ),
                        child: Center(
                          child: Image.asset(
                            AppAssets.logo,
                            width: 44,
                            height: 44,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) => const Icon(
                              Icons.verified_rounded,
                              size: 44,
                              color: Colors.green,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 8,
                        bottom: 12,
                        child: Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: Colors.green,
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.green.withOpacity(0.35),
                                blurRadius: 14,
                                offset: const Offset(0, 6),
                              ),
                            ],
                          ),
                          child: const Icon(
                            Icons.check,
                            color: Colors.white,
                            size: 18,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.12),
              borderRadius: BorderRadius.circular(999),
              border: Border.all(color: Colors.green.withOpacity(0.24)),
            ),
            child: const Text(
              "KYC DONE",
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w900,
                color: Colors.green,
                letterSpacing: 0.3,
              ),
            ),
          ),

          const SizedBox(height: 14),

          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: text,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            widget.subtitle,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w700,
              height: 1.45,
              color: sub,
            ),
          ),

          const SizedBox(height: 18),

          Row(
            children: List.generate(
              3,
              (index) => Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index == 2 ? 0 : 10),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF171717)
                        : const Color(0xFFF8FAF8),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: border.withOpacity(0.55)),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        index == 0
                            ? Icons.verified_user_outlined
                            : index == 1
                            ? Icons.security_rounded
                            : Icons.task_alt_rounded,
                        color: Colors.green,
                        size: 20,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        index == 0
                            ? "Verified"
                            : index == 1
                            ? "Secure"
                            : "Completed",
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w800,
                          color: text,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),

          if (widget.onViewTap != null) ...[
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.onViewTap,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                icon: const Icon(Icons.visibility_outlined, size: 18),
                label: const Text(
                  "View KYC",
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
