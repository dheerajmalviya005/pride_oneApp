import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../app/routes.dart';
import '../../../../core/constants/colors.dart';
import '../../../../screens/bottom_all_navigation/main_nav.dart';

enum PaymentResultStatus { success, pending, failed }

class PaymentStatusScreen extends StatefulWidget {
  final PaymentResultStatus status;
  final String title;
  final String message;
  final String? orderId;
  final String primaryButtonText;
  final String? secondaryButtonText;
  final VoidCallback? onPrimaryTap;
  final VoidCallback? onSecondaryTap;

  const PaymentStatusScreen({
    super.key,
    required this.status,
    required this.title,
    required this.message,
    this.orderId,
    this.primaryButtonText = "Done",
    this.secondaryButtonText,
    this.onPrimaryTap,
    this.onSecondaryTap,
  });

  @override
  State<PaymentStatusScreen> createState() => _PaymentStatusScreenState();
}

class _PaymentStatusScreenState extends State<PaymentStatusScreen>
    with TickerProviderStateMixin {
  late final AnimationController _entryController;
  late final AnimationController _pulseController;
  late final AnimationController _floatController;
  late final AnimationController _rotateController;
  late final AnimationController _ringController;

  late final Animation<double> _scaleAnim;
  late final Animation<double> _fadeAnim;
  late final Animation<Offset> _slideAnim;

  late PaymentResultStatus _currentStatus;
  late String _currentTitle;
  late String _currentMessage;

  Timer? _pendingFailTimer;

  @override
  void initState() {
    super.initState();

    _currentStatus = widget.status;
    _currentTitle = widget.title;
    _currentMessage = widget.message;

    _entryController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1600),
    )..repeat(reverse: true);

    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2800),
    )..repeat();

    _rotateController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1800),
    );

    _ringController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 2200),
    )..repeat();

    _scaleAnim = CurvedAnimation(
      parent: _entryController,
      curve: Curves.elasticOut,
    );

    _fadeAnim = CurvedAnimation(
      parent: _entryController,
      curve: Curves.easeOut,
    );

    _slideAnim = Tween<Offset>(begin: const Offset(0, 0.08), end: Offset.zero)
        .animate(
          CurvedAnimation(parent: _entryController, curve: Curves.easeOutCubic),
        );

    _entryController.forward();

    _handleStatusBehavior();
  }

  void _handleStatusBehavior() {
    _pendingFailTimer?.cancel();

    if (_currentStatus == PaymentResultStatus.pending) {
      _rotateController.repeat();

      _pendingFailTimer = Timer(const Duration(seconds: 5), () {
        if (!mounted) return;

        setState(() {
          _currentStatus = PaymentResultStatus.failed;
          _currentTitle = "Payment Failed";
          _currentMessage =
              "We could not confirm your payment in time. Please try again.";
        });

        _rotateController.stop();
        _entryController.forward(from: 0);
      });
    } else {
      _rotateController.stop();
    }
  }

  @override
  void dispose() {
    _pendingFailTimer?.cancel();
    _entryController.dispose();
    _pulseController.dispose();
    _floatController.dispose();
    _rotateController.dispose();
    _ringController.dispose();
    super.dispose();
  }

  Color _statusColor(BuildContext context) {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        return AppColors.success(context);
      case PaymentResultStatus.pending:
        return AppColors.primary;
      case PaymentResultStatus.failed:
        return AppColors.danger(context);
    }
  }

  Color _softBg(BuildContext context) {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        return AppColors.isDark(context)
            ? const Color(0xFF102017)
            : AppColors.lightSuccessSoft;
      case PaymentResultStatus.pending:
        return AppColors.isDark(context)
            ? const Color(0xFF2A210A)
            : AppColors.lightSurfaceWarm;
      case PaymentResultStatus.failed:
        return AppColors.isDark(context)
            ? const Color(0xFF241111)
            : AppColors.lightDangerSoft;
    }
  }

  IconData _statusIcon() {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        return Icons.check_rounded;
      case PaymentResultStatus.pending:
        return Icons.access_time_rounded;
      case PaymentResultStatus.failed:
        return Icons.close_rounded;
    }
  }

  String _statusTag() {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        return "PAYMENT SUCCESS";
      case PaymentResultStatus.pending:
        return "PAYMENT PENDING";
      case PaymentResultStatus.failed:
        return "PAYMENT FAILED";
    }
  }

  String _primaryButtonText() {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        return "Done";
      case PaymentResultStatus.pending:
        return "Check Again";
      case PaymentResultStatus.failed:
        return "Try Again";
    }
  }

  String? _secondaryButtonText() {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        return "Go Home";
      case PaymentResultStatus.pending:
        return null;
      case PaymentResultStatus.failed:
        return null;
    }
  }

  void _handlePrimaryTap() {
    switch (_currentStatus) {
      case PaymentResultStatus.success:
        _goToHomeTab();
        break;

      case PaymentResultStatus.pending:
        if (widget.onPrimaryTap != null) {
          widget.onPrimaryTap!();
          return;
        }
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.planGridScreen, (route) => false);
        break;

      case PaymentResultStatus.failed:
        if (widget.onPrimaryTap != null) {
          widget.onPrimaryTap!();
          return;
        }
        Navigator.of(
          context,
        ).pushNamedAndRemoveUntil(AppRoutes.planGridScreen, (route) => false);
        break;
    }
  }

  void _handleSecondaryTap() {
    if (_currentStatus == PaymentResultStatus.success) {
      _goToHomeTab();
      return;
    }

    if (widget.onSecondaryTap != null) {
      widget.onSecondaryTap!();
    }
  }

  void _goToHomeTab() {
    print("GO TO HOME TAB");
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const MainNav(initialIndex: 0)),
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final text = AppColors.text(context);
    final subText = AppColors.textMuted(context);
    final card = AppColors.card(context);
    final border = AppColors.border(context);
    final statusColor = _statusColor(context);
    final softBg = _softBg(context);

    return PopScope(
      canPop: _currentStatus == PaymentResultStatus.success,
      child: AnnotatedRegion<SystemUiOverlayStyle>(
        value: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
              ),
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: Container(
            decoration: BoxDecoration(
              gradient: AppColors.pageGradient(context),
            ),
            child: SafeArea(
              child: Stack(
                children: [
                  Positioned.fill(
                    child: IgnorePointer(
                      child: AnimatedBuilder(
                        animation: _floatController,
                        builder: (_, __) {
                          return CustomPaint(
                            painter: _BackgroundParticlesPainter(
                              progress: _floatController.value,
                              color: statusColor.withOpacity(
                                isDark ? 0.14 : 0.12,
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                  Center(
                    child: FadeTransition(
                      opacity: _fadeAnim,
                      child: SlideTransition(
                        position: _slideAnim,
                        child: ScaleTransition(
                          scale: _scaleAnim,
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 20),
                            child: Container(
                              width: double.infinity,
                              constraints: const BoxConstraints(maxWidth: 460),
                              padding: const EdgeInsets.fromLTRB(
                                22,
                                22,
                                22,
                                20,
                              ),
                              decoration: BoxDecoration(
                                color: card,
                                borderRadius: BorderRadius.circular(30),
                                border: Border.all(
                                  color: border.withOpacity(0.7),
                                ),
                                boxShadow: [
                                  if (!isDark)
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.08),
                                      blurRadius: 28,
                                      offset: const Offset(0, 18),
                                    ),
                                ],
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  _AnimatedStatusHero(
                                    status: _currentStatus,
                                    statusColor: statusColor,
                                    softBg: softBg,
                                    pulseController: _pulseController,
                                    rotateController: _rotateController,
                                    ringController: _ringController,
                                    icon: _statusIcon(),
                                  ),
                                  const SizedBox(height: 22),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: softBg,
                                      borderRadius: BorderRadius.circular(999),
                                      border: Border.all(
                                        color: statusColor.withOpacity(0.28),
                                      ),
                                    ),
                                    child: Text(
                                      _statusTag(),
                                      style: TextStyle(
                                        color: statusColor,
                                        fontWeight: FontWeight.w900,
                                        fontSize: 11.8,
                                        letterSpacing: 0.6,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    _currentTitle,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 26,
                                      height: 1.15,
                                      fontWeight: FontWeight.w900,
                                      color: text,
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _currentMessage,
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14.5,
                                      height: 1.5,
                                      fontWeight: FontWeight.w600,
                                      color: subText,
                                    ),
                                  ),
                                  // if (widget.orderId != null &&
                                  //     widget.orderId!.trim().isNotEmpty) ...[
                                  //   const SizedBox(height: 20),
                                  //   Container(
                                  //     width: double.infinity,
                                  //     padding: const EdgeInsets.all(14),
                                  //     decoration: BoxDecoration(
                                  //       color: AppColors.isDark(context)
                                  //           ? const Color(0xFF191919)
                                  //           : const Color(0xFFF8F8F8),
                                  //       borderRadius: BorderRadius.circular(18),
                                  //       border: Border.all(
                                  //         color: border.withOpacity(0.7),
                                  //       ),
                                  //     ),
                                  //     // child: Column(
                                  //     //   crossAxisAlignment:
                                  //     //       CrossAxisAlignment.start,
                                  //     //   children: [
                                  //     //     Text(
                                  //     //       "Order ID",
                                  //     //       style: TextStyle(
                                  //     //         color: subText,
                                  //     //         fontSize: 12,
                                  //     //         fontWeight: FontWeight.w700,
                                  //     //       ),
                                  //     //     ),
                                  //     //     const SizedBox(height: 6),
                                  //     //     SelectableText(
                                  //     //       widget.orderId!,
                                  //     //       style: TextStyle(
                                  //     //         color: text,
                                  //     //         fontSize: 13,
                                  //     //         fontWeight: FontWeight.w800,
                                  //     //       ),
                                  //     //     ),
                                  //     //   ],
                                  //     // ),
                                  //   ),
                                  // ],
                                  const SizedBox(height: 24),
                                  SizedBox(
                                    width: double.infinity,
                                    child: ElevatedButton(
                                      onPressed: _handlePrimaryTap,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor:
                                            statusColor == AppColors.primary
                                            ? AppColors.primary
                                            : statusColor,
                                        foregroundColor: Colors.white,
                                        elevation: 0,
                                        padding: const EdgeInsets.symmetric(
                                          vertical: 15,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            18,
                                          ),
                                        ),
                                      ),
                                      child: Text(
                                        _primaryButtonText(),
                                        style: const TextStyle(
                                          fontSize: 15,
                                          fontWeight: FontWeight.w900,
                                        ),
                                      ),
                                    ),
                                  ),
                                  if (_secondaryButtonText() != null) ...[
                                    const SizedBox(height: 10),
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton(
                                        onPressed: _handleSecondaryTap,
                                        style: OutlinedButton.styleFrom(
                                          side: BorderSide(
                                            color: border.withOpacity(0.85),
                                          ),
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 15,
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              18,
                                            ),
                                          ),
                                        ),
                                        child: Text(
                                          _secondaryButtonText()!,
                                          style: TextStyle(
                                            fontSize: 14.5,
                                            fontWeight: FontWeight.w800,
                                            color: text,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _AnimatedStatusHero extends StatelessWidget {
  final PaymentResultStatus status;
  final Color statusColor;
  final Color softBg;
  final AnimationController pulseController;
  final AnimationController rotateController;
  final AnimationController ringController;
  final IconData icon;

  const _AnimatedStatusHero({
    required this.status,
    required this.statusColor,
    required this.softBg,
    required this.pulseController,
    required this.rotateController,
    required this.ringController,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 170,
      width: 170,
      child: Stack(
        alignment: Alignment.center,
        children: [
          AnimatedBuilder(
            animation: ringController,
            builder: (_, __) {
              final t = ringController.value;
              return CustomPaint(
                size: const Size(170, 170),
                painter: _RingPainter(
                  color: statusColor.withOpacity(0.18),
                  progress: t,
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: pulseController,
            builder: (_, __) {
              final pulse = 1 + (pulseController.value * 0.08);
              return Transform.scale(
                scale: pulse,
                child: Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: softBg,
                    boxShadow: [
                      BoxShadow(
                        color: statusColor.withOpacity(0.16),
                        blurRadius: 32,
                        spreadRadius: 4,
                      ),
                    ],
                    border: Border.all(
                      color: statusColor.withOpacity(0.22),
                      width: 1.4,
                    ),
                  ),
                ),
              );
            },
          ),
          if (status == PaymentResultStatus.pending)
            AnimatedBuilder(
              animation: rotateController,
              builder: (_, __) {
                return Transform.rotate(
                  angle: rotateController.value * math.pi * 2,
                  child: SizedBox(
                    height: 132,
                    width: 132,
                    child: CustomPaint(
                      painter: _PendingArcPainter(color: statusColor),
                    ),
                  ),
                );
              },
            ),
          Container(
            height: 92,
            width: 92,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: statusColor,
            ),
            child: Center(
              child: status == PaymentResultStatus.pending
                  ? RotationTransition(
                      turns: rotateController,
                      child: Icon(icon, color: Colors.white, size: 40),
                    )
                  : TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.75, end: 1),
                      duration: const Duration(milliseconds: 700),
                      curve: Curves.elasticOut,
                      builder: (_, value, child) {
                        return Transform.scale(scale: value, child: child);
                      },
                      child: Icon(icon, color: Colors.white, size: 42),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PendingArcPainter extends CustomPainter {
  final Color color;

  _PendingArcPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..shader = SweepGradient(
        colors: [color.withOpacity(0.0), color.withOpacity(0.2), color],
      ).createShader(rect);

    canvas.drawArc(
      Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2),
      -math.pi / 2,
      math.pi * 1.35,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant _PendingArcPainter oldDelegate) => false;
}

class _RingPainter extends CustomPainter {
  final Color color;
  final double progress;

  _RingPainter({required this.color, required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    for (int i = 0; i < 2; i++) {
      final p = ((progress + (i * 0.5)) % 1.0);
      final radius = 56 + (p * 36);
      final opacity = (1 - p).clamp(0.0, 1.0) * 0.8;

      final paint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5
        ..color = color.withOpacity(opacity);

      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}

class _BackgroundParticlesPainter extends CustomPainter {
  final double progress;
  final Color color;

  _BackgroundParticlesPainter({required this.progress, required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;

    final particles = <Offset>[
      Offset(size.width * 0.18, size.height * 0.18),
      Offset(size.width * 0.82, size.height * 0.16),
      Offset(size.width * 0.12, size.height * 0.72),
      Offset(size.width * 0.88, size.height * 0.76),
      Offset(size.width * 0.25, size.height * 0.88),
      Offset(size.width * 0.74, size.height * 0.34),
      Offset(size.width * 0.32, size.height * 0.28),
      Offset(size.width * 0.64, size.height * 0.9),
    ];

    for (int i = 0; i < particles.length; i++) {
      final base = particles[i];
      final dx = math.sin((progress * 2 * math.pi) + i) * 10;
      final dy = math.cos((progress * 2 * math.pi) + i) * 8;
      final radius = 4 + (i % 3) * 2.2;

      canvas.drawCircle(Offset(base.dx + dx, base.dy + dy), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BackgroundParticlesPainter oldDelegate) =>
      oldDelegate.progress != progress || oldDelegate.color != color;
}
