import 'package:flutter/material.dart';
import '../../../../core/toast/toast_provider.dart';
import './snap_trade_widget.dart';

class SnapTradeScreen extends StatelessWidget {
  const SnapTradeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return ToastProvider(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SnapTradeWidget(timeframe: "1m", preset: "Default"),
        ),
      ),
    );
  }
}
