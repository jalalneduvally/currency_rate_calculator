import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

class SplashLogo extends StatelessWidget {
  const SplashLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: const Icon(
        Icons.currency_exchange,
        size: 60,
        color: Color(0xFF6750A4),
      ),
    )
        .animate()
        .scale(
          duration: const Duration(milliseconds: 800),
          curve: Curves.elasticOut,
        )
        .then()
        .shimmer(
          duration: const Duration(milliseconds: 1000),
          color: Colors.white.withOpacity(0.3),
        );
  }
}
