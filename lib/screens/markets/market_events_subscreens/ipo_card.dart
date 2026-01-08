import 'package:flutter/material.dart';

class IpoCardWidget extends StatelessWidget {
  const IpoCardWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 140,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFEFEFEF), width: 1.5),
      ),
      child: const Center(child: Text("IPO Card")),
    );
  }
}
