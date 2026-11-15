import 'dart:ui';

// ignore: deprecated_member_use
import 'package:flutter/material.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    required this.child,
    this.padding = const EdgeInsets.all(20),
    super.key,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              // Keep compatibility with the declared Flutter 3.19 minimum.
              // ignore: deprecated_member_use
              color: Colors.white.withOpacity(0.78),
              // ignore: deprecated_member_use
              border: Border.all(color: Colors.white.withOpacity(0.95)),
              borderRadius: BorderRadius.circular(24),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14223C34),
                  blurRadius: 28,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: child,
          ),
        ),
      );
}
