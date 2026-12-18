import 'package:flutter/material.dart';

class SafeVoyLogo extends StatelessWidget {
  final double size;
  final double borderRadius;
  final List<BoxShadow>? boxShadow;

  const SafeVoyLogo({
    super.key,
    this.size = 26,
    this.borderRadius = 6,
    this.boxShadow,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: boxShadow,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/logo.png',
        fit: BoxFit.cover,
      ),
    );
  }
}
