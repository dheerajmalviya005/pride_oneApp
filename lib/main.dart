import 'dart:io';
import 'package:flutter/material.dart';
import 'app/app.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // ✅ DEV ONLY: SSL handshake bypass (HandshakeException fix)
  HttpOverrides.global = _DevHttpOverrides();

  runApp(const PrideOneApp());
}

class _DevHttpOverrides extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) {
    final client = super.createHttpClient(context);
    client.badCertificateCallback =
        (X509Certificate cert, String host, int port) => true;
    return client;
  }
}
