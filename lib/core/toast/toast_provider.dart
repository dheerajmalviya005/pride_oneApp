import 'dart:async';
import 'package:flutter/material.dart';

class ToastOptions {
  final String type; // success | error | info | warn
  final String title;
  final String message;
  final int durationMs;

  const ToastOptions({this.type = "info", this.title = "", this.message = "", this.durationMs = 3000});
}

class ToastController {
  void Function(ToastOptions opts)? _show;
  void Function({bool immediate})? _hide;

  void showToast(ToastOptions opts) => _show?.call(opts);
  void hideToast({bool immediate = false}) => _hide?.call(immediate: immediate);
}

final toastCtrl = ToastController();

class ToastProvider extends StatefulWidget {
  final Widget child;
  const ToastProvider({super.key, required this.child});

  @override
  State<ToastProvider> createState() => _ToastProviderState();
}

class _ToastProviderState extends State<ToastProvider> with SingleTickerProviderStateMixin {
  OverlayEntry? _entry;
  Timer? _timer;

  late final AnimationController _ac = AnimationController(vsync: this, duration: const Duration(milliseconds: 240));

  late final Animation<double> _opacity = CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic);

  late final Animation<Offset> _slide = Tween<Offset>(begin: const Offset(0, -0.25), end: Offset.zero).animate(CurvedAnimation(parent: _ac, curve: Curves.easeOutCubic));

  ToastOptions _opts = const ToastOptions();

  @override
  void initState() {
    super.initState();

    toastCtrl._show = (opts) => _show(opts);
    toastCtrl._hide = ({bool immediate = false}) => _hide(immediate: immediate);
  }

  @override
  void dispose() {
    _timer?.cancel();
    _removeEntry();
    _ac.dispose();
    super.dispose();
  }

  Color _bgByType(String t) {
    switch (t) {
      case "success":
        return const Color(0xFF0F9D58);
      case "error":
        return const Color(0xFFD93025);
      case "warn":
        return const Color(0xFFF9AB00);
      default:
        return const Color(0xFF1A73E8);
    }
  }

  void _removeEntry() {
    _entry?.remove();
    _entry = null;
  }

  void _show(ToastOptions opts) {
    _timer?.cancel();
    _opts = opts;

    if (_entry == null) {
      _entry = OverlayEntry(
        builder: (_) => _ToastOverlay(opacity: _opacity, slide: _slide, opts: _opts, bg: _bgByType(_opts.type), onClose: () => _hide()),
      );

      Overlay.of(context, rootOverlay: true).insert(_entry!);
    } else {
      _entry!.markNeedsBuild();
    }

    _ac.stop();
    _ac.value = 0;
    _ac.forward();

    _timer = Timer(Duration(milliseconds: _opts.durationMs), () => _hide());
  }

  void _hide({bool immediate = false}) {
    _timer?.cancel();

    if (_entry == null) return;

    if (immediate) {
      _ac.stop();
      _removeEntry();
      return;
    }

    _ac.reverse().whenComplete(() {
      _removeEntry();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Overlay(initialEntries: [OverlayEntry(builder: (_) => widget.child)]);
  }
}

class _ToastOverlay extends StatelessWidget {
  final Animation<double> opacity;
  final Animation<Offset> slide;
  final ToastOptions opts;
  final Color bg;
  final VoidCallback onClose;

  const _ToastOverlay({required this.opacity, required this.slide, required this.opts, required this.bg, required this.onClose});

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: false,
      child: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: FadeTransition(
            opacity: opacity,
            child: SlideTransition(
              position: slide,
              child: Container(
                margin: const EdgeInsets.only(top: 8),
                padding: const EdgeInsets.symmetric(horizontal: 12),
                width: double.infinity,
                child: Material(
                  color: Colors.transparent,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: const [BoxShadow(color: Color(0x33000000), blurRadius: 12, offset: Offset(0, 6))],
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (opts.title.isNotEmpty)
                                Text(
                                  opts.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w700),
                                ),
                              if (opts.message.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  opts.message,
                                  maxLines: 3,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(color: Colors.white, fontSize: 13.5, fontWeight: FontWeight.w600),
                                ),
                              ],
                            ],
                          ),
                        ),
                        const SizedBox(width: 10),
                        InkWell(
                          onTap: onClose,
                          child: const Padding(
                            padding: EdgeInsets.only(left: 6, top: 2),
                            child: Text(
                              "✕",
                              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w800),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
