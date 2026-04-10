import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../../core/constants/colors.dart';
import '../../../services/user_service.dart';

Future<void> showFiiDiiModal(BuildContext context) {
  return showDialog(
    context: context,
    barrierDismissible: true,
    builder: (_) => const FiiDiiWebViewModal(),
  );
}

class FiiDiiWebViewModal extends StatefulWidget {
  const FiiDiiWebViewModal({super.key});

  @override
  State<FiiDiiWebViewModal> createState() => _FiiDiiWebViewModalState();
}

class _FiiDiiWebViewModalState extends State<FiiDiiWebViewModal> {
  late final WebViewController controller;
  final UserService _userService = UserService();

  bool loading = true;

  String _html = '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
      user-select: none;
      -webkit-user-select: none;
    }

    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      overflow: hidden;
      background: transparent;
      font-family: Arial, sans-serif;
      color: #E5E7EB;
    }

    body {
      display: flex;
      justify-content: center;
      align-items: center;
    }

    .cube-wrap {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      width: 100%;
    }

    .scene {
      width: 220px;
      height: 220px;
      perspective: 900px;
      display: flex;
      justify-content: center;
      align-items: center;
    }

    .cube {
      position: relative;
      width: 220px;
      height: 220px;
      transform-style: preserve-3d;
      animation: spin 16s linear infinite;
      transform: rotateX(-18deg) rotateY(0deg);
      cursor: grab;
    }

    .cube.paused {
      animation-play-state: paused;
      cursor: grabbing;
    }

    .face {
      position: absolute;
      width: 220px;
      height: 220px;
      background: #0B1220;
      border: 1.5px solid #334155;
      display: flex;
      align-items: center;
      justify-content: center;
      text-align: center;
      padding: 14px;
      backface-visibility: hidden;
      -webkit-backface-visibility: hidden;
    }

    .right, .left {
      border-color: #ef4444;
    }

    .front  { transform: rotateY(0deg) translateZ(110px); }
    .back   { transform: rotateY(180deg) translateZ(110px); }
    .right  { transform: rotateY(90deg) translateZ(110px); }
    .left   { transform: rotateY(-90deg) translateZ(110px); }
    .top    { transform: rotateX(90deg) translateZ(110px); }
    .bottom { transform: rotateX(-90deg) translateZ(110px); }

    .face-content h3 {
      margin: 0 0 8px;
      font-size: 22px;
      font-weight: 700;
      line-height: 1.1;
    }

    .face-content small {
      display: block;
      margin-bottom: 12px;
      font-size: 16px;
      opacity: 0.9;
    }

    .face-content p {
      margin: 8px 0;
      font-size: 15px;
    }

    .row {
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 6px;
    }

    .blue {
      color: #60A5FA;
      font-weight: 800;
    }

    .red {
      color: #EF4444;
      font-weight: 800;
    }

    .blank-face {
      width: 100%;
      height: 100%;
      background: transparent;
    }

    .shadow {
      width: 150px;
      height: 18px;
      margin-top: 18px;
      border-radius: 999px;
      background: radial-gradient(
        circle,
        rgba(0,0,0,.45) 0%,
        rgba(0,0,0,.14) 55%,
        transparent 100%
      );
    }

    @keyframes spin {
      from { transform: rotateX(-18deg) rotateY(0deg); }
      to   { transform: rotateX(-18deg) rotateY(360deg); }
    }
  </style>
</head>
<body>
  <div class="cube-wrap">
    <div class="scene">
      <div class="cube" id="cube">
        <div class="face front">
          <div class="face-content">
            <h3>DII</h3>
            <small>--</small>
            <p>Buy: <span class="blue">0.00</span></p>
            <p>Sell: <span class="blue">0.00</span></p>
            <div class="row">
              <p>NET: <span class="blue">0.00</span></p>
              <span class="blue">↑</span>
            </div>
          </div>
        </div>

        <div class="face back">
          <div class="face-content">
            <h3>DII</h3>
            <small>--</small>
            <p>Buy: <span class="blue">0.00</span></p>
            <p>Sell: <span class="blue">0.00</span></p>
            <div class="row">
              <p>NET: <span class="blue">0.00</span></p>
              <span class="blue">↑</span>
            </div>
          </div>
        </div>

        <div class="face right">
          <div class="face-content">
            <h3>FII/FPI</h3>
            <small>--</small>
            <p>Buy: <span class="blue">0.00</span></p>
            <p>Sell: <span class="red">0.00</span></p>
            <div class="row">
              <p>NET: <span class="red">0.00</span></p>
              <span class="red">↓</span>
            </div>
          </div>
        </div>

        <div class="face left">
          <div class="face-content">
            <h3>FII/FPI</h3>
            <small>--</small>
            <p>Buy: <span class="blue">0.00</span></p>
            <p>Sell: <span class="red">0.00</span></p>
            <div class="row">
              <p>NET: <span class="red">0.00</span></p>
              <span class="red">↓</span>
            </div>
          </div>
        </div>

        <div class="face top">
          <div class="blank-face"></div>
        </div>

        <div class="face bottom">
          <div class="blank-face"></div>
        </div>
      </div>
    </div>
    <div class="shadow"></div>
  </div>

  <script>
    const cube = document.getElementById('cube');

    function pauseCube() {
      cube.classList.add('paused');
    }

    function resumeCube() {
      cube.classList.remove('paused');
    }

    cube.addEventListener('mousedown', pauseCube);
    cube.addEventListener('mouseup', resumeCube);
    cube.addEventListener('mouseleave', resumeCube);

    cube.addEventListener('touchstart', pauseCube, { passive: true });
    cube.addEventListener('touchend', resumeCube);
    cube.addEventListener('touchcancel', resumeCube);
  </script>
</body>
</html>
''';

  @override
  void initState() {
    super.initState();

    controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..setBackgroundColor(const Color(0x00000000))
      ..setNavigationDelegate(
        NavigationDelegate(
          onPageFinished: (_) {
            if (mounted) {
              setState(() => loading = false);
            }
          },
        ),
      );

    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() => loading = true);

      final res = await _userService.getLatestFiiDiiTrade();
      final html = _buildHtmlFromApi(res);
      _html = html;

      await controller.loadHtmlString(_html);

      if (mounted) {
        setState(() => loading = false);
      }
    } catch (e) {
      await controller.loadHtmlString(_html);

      if (mounted) {
        setState(() => loading = false);
      }
    }
  }

  String _buildHtmlFromApi(Map<String, dynamic> res) {
    final data = res['data'];

    Map<String, dynamic> dii = {};
    Map<String, dynamic> fii = {};

    if (data is List) {
      for (final item in data) {
        if (item is Map<String, dynamic>) {
          final type = (item['type'] ?? item['name'] ?? item['category'] ?? '')
              .toString()
              .toUpperCase();

          if (type.contains('DII')) {
            dii = Map<String, dynamic>.from(item);
          } else if (type.contains('FII') || type.contains('FPI')) {
            fii = Map<String, dynamic>.from(item);
          }
        }
      }

      if (dii.isEmpty && data.isNotEmpty && data.first is Map<String, dynamic>) {
        dii = Map<String, dynamic>.from(data.first);
      }

      if (fii.isEmpty && data.length > 1 && data[1] is Map<String, dynamic>) {
        fii = Map<String, dynamic>.from(data[1]);
      }
    }

    final latestKey =
        (res['latest_key'] ?? dii['date'] ?? fii['date'] ?? '--').toString();

    final fallbackDate = _extractDateFromLatestKey(latestKey);

    final diiTitle =
        (dii['type'] ?? dii['name'] ?? dii['category'] ?? 'DII').toString();
    final diiDate = (dii['date'] ?? fallbackDate).toString();
    final diiBuy = _formatNum(dii['buyValue'] ?? dii['buy']);
    final diiSell = _formatNum(dii['sellValue'] ?? dii['sell']);
    final diiNetRaw = _toDouble(dii['netValue'] ?? dii['net']);
    final diiNet = _formatNum(dii['netValue'] ?? dii['net']);
    final diiNetClass = diiNetRaw >= 0 ? 'blue' : 'red';
    final diiArrow = diiNetRaw >= 0 ? '↑' : '↓';
    final diiSellClass = diiNetRaw >= 0 ? 'blue' : 'red';

    final fiiTitle =
        (fii['type'] ?? fii['name'] ?? fii['category'] ?? 'FII/FPI').toString();
    final fiiDate = (fii['date'] ?? fallbackDate).toString();
    final fiiBuy = _formatNum(fii['buyValue'] ?? fii['buy']);
    final fiiSell = _formatNum(fii['sellValue'] ?? fii['sell']);
    final fiiNetRaw = _toDouble(fii['netValue'] ?? fii['net']);
    final fiiNet = _formatNum(fii['netValue'] ?? fii['net']);
    final fiiNetClass = fiiNetRaw >= 0 ? 'blue' : 'red';
    final fiiArrow = fiiNetRaw >= 0 ? '↑' : '↓';
    final fiiSellClass = fiiNetRaw >= 0 ? 'blue' : 'red';

    return '''
<!DOCTYPE html>
<html>
<head>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
      user-select: none;
      -webkit-user-select: none;
    }

    html, body {
      margin: 0;
      padding: 0;
      width: 100%;
      height: 100%;
      overflow: hidden;
      background: transparent;
      font-family: Arial, sans-serif;
      color: #E5E7EB;
    }

    body {
      display: flex;
      justify-content: center;
      align-items: center;
    }

    .cube-wrap {
      display: flex;
      flex-direction: column;
      align-items: center;
      justify-content: center;
      width: 100%;
    }

    .scene {
      width: 220px;
      height: 220px;
      perspective: 900px;
      display: flex;
      justify-content: center;
      align-items: center;
    }

    .cube {
      position: relative;
      width: 220px;
      height: 220px;
      transform-style: preserve-3d;
      animation: spin 16s linear infinite;
      transform: rotateX(-18deg) rotateY(0deg);
      cursor: grab;
    }

    .cube.paused {
      animation-play-state: paused;
      cursor: grabbing;
    }

    .face {
      position: absolute;
      width: 220px;
      height: 220px;
      background: #0B1220;
      border: 1.5px solid #334155;
      display: flex;
      align-items: center;
      justify-content: center;
      text-align: center;
      padding: 14px;
      backface-visibility: hidden;
      -webkit-backface-visibility: hidden;
    }

    .right, .left {
      border-color: #ef4444;
    }

    .front  { transform: rotateY(0deg) translateZ(110px); }
    .back   { transform: rotateY(180deg) translateZ(110px); }
    .right  { transform: rotateY(90deg) translateZ(110px); }
    .left   { transform: rotateY(-90deg) translateZ(110px); }
    .top    { transform: rotateX(90deg) translateZ(110px); }
    .bottom { transform: rotateX(-90deg) translateZ(110px); }

    .face-content h3 {
      margin: 0 0 8px;
      font-size: 22px;
      font-weight: 700;
      line-height: 1.1;
    }

    .face-content small {
      display: block;
      margin-bottom: 12px;
      font-size: 16px;
      opacity: 0.9;
    }

    .face-content p {
      margin: 8px 0;
      font-size: 15px;
    }

    .row {
      display: flex;
      align-items: center;
      justify-content: center;
      gap: 6px;
    }

    .blue {
      color: #60A5FA;
      font-weight: 800;
    }

    .red {
      color: #EF4444;
      font-weight: 800;
    }

    .blank-face {
      width: 100%;
      height: 100%;
      background: transparent;
    }

    .shadow {
      width: 150px;
      height: 18px;
      margin-top: 18px;
      border-radius: 999px;
      background: radial-gradient(
        circle,
        rgba(0,0,0,.45) 0%,
        rgba(0,0,0,.14) 55%,
        transparent 100%
      );
    }

    @keyframes spin {
      from { transform: rotateX(-18deg) rotateY(0deg); }
      to   { transform: rotateX(-18deg) rotateY(360deg); }
    }
  </style>
</head>
<body>
  <div class="cube-wrap">
    <div class="scene">
      <div class="cube" id="cube">
        <div class="face front">
          <div class="face-content">
            <h3>$diiTitle</h3>
            <small>$diiDate</small>
            <p>Buy: <span class="blue">$diiBuy</span></p>
            <p>Sell: <span class="$diiSellClass">$diiSell</span></p>
            <div class="row">
              <p>NET: <span class="$diiNetClass">$diiNet</span></p>
              <span class="$diiNetClass">$diiArrow</span>
            </div>
          </div>
        </div>

        <div class="face back">
          <div class="face-content">
            <h3>$diiTitle</h3>
            <small>$diiDate</small>
            <p>Buy: <span class="blue">$diiBuy</span></p>
            <p>Sell: <span class="$diiSellClass">$diiSell</span></p>
            <div class="row">
              <p>NET: <span class="$diiNetClass">$diiNet</span></p>
              <span class="$diiNetClass">$diiArrow</span>
            </div>
          </div>
        </div>

        <div class="face right">
          <div class="face-content">
            <h3>$fiiTitle</h3>
            <small>$fiiDate</small>
            <p>Buy: <span class="blue">$fiiBuy</span></p>
            <p>Sell: <span class="$fiiSellClass">$fiiSell</span></p>
            <div class="row">
              <p>NET: <span class="$fiiNetClass">$fiiNet</span></p>
              <span class="$fiiNetClass">$fiiArrow</span>
            </div>
          </div>
        </div>

        <div class="face left">
          <div class="face-content">
            <h3>$fiiTitle</h3>
            <small>$fiiDate</small>
            <p>Buy: <span class="blue">$fiiBuy</span></p>
            <p>Sell: <span class="$fiiSellClass">$fiiSell</span></p>
            <div class="row">
              <p>NET: <span class="$fiiNetClass">$fiiNet</span></p>
              <span class="$fiiNetClass">$fiiArrow</span>
            </div>
          </div>
        </div>

        <div class="face top">
          <div class="blank-face"></div>
        </div>

        <div class="face bottom">
          <div class="blank-face"></div>
        </div>
      </div>
    </div>
    <div class="shadow"></div>
  </div>

  <script>
    const cube = document.getElementById('cube');

    function pauseCube() {
      cube.classList.add('paused');
    }

    function resumeCube() {
      cube.classList.remove('paused');
    }

    cube.addEventListener('mousedown', pauseCube);
    cube.addEventListener('mouseup', resumeCube);
    cube.addEventListener('mouseleave', resumeCube);

    cube.addEventListener('touchstart', pauseCube, { passive: true });
    cube.addEventListener('touchend', resumeCube);
    cube.addEventListener('touchcancel', resumeCube);
  </script>
</body>
</html>
''';
  }

  String _extractDateFromLatestKey(String latestKey) {
    final match = RegExp(r'(\d{4}-\d{2}-\d{2})').firstMatch(latestKey);
    return match?.group(1) ?? '--';
  }

  double _toDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is num) return value.toDouble();
    return double.tryParse(
          value.toString().replaceAll(',', '').trim(),
        ) ??
        0.0;
  }

  String _formatNum(dynamic value) {
    final number = _toDouble(value);
    return number.toStringAsFixed(2);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: SizedBox(
        height: 420,
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(24),
              child: Padding(
                padding: const EdgeInsets.only(top: 36),
                child: WebViewWidget(controller: controller),
              ),
            ),
            if (loading)
              Positioned.fill(
                child: Center(
                  child: CircularProgressIndicator(
                    color: AppColors.primary,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}