import 'package:flutter/material.dart';
import '../../../../core/toast/toast_provider.dart';
import './snap_trade_widget.dart';

class SnapTradeScreen extends StatelessWidget {
  final String symbol;
  final String name;
  final String imageUrl;

  const SnapTradeScreen({
    super.key,
    required this.symbol,
    required this.name,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    return ToastProvider(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SnapTradeWidget(
            timeframe: "1d",
            preset: "Default",
            symbol: symbol,
            name: name,
            imageUrl: imageUrl,
          ),
        ),
      ),
    );
  }
}