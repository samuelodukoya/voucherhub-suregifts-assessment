import 'package:flutter/material.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 44, this.framed = false});

  final double size;
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final logo = Image.asset(
      'assets/brand/suregifts.png',
      width: size,
      height: size,
      fit: BoxFit.contain,
      semanticLabel: 'SureGifts logo',
    );

    if (!framed) return logo;

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.07),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.14),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: logo,
    );
  }
}
