import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../theme/app_typography.dart';

/// My OD medical shield mark: teal rounded square with a white shield and cross.
class MyOdLogo extends StatelessWidget {
  final double size;
  final double radius;
  const MyOdLogo({super.key, this.size = 40, this.radius = 12});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.primary,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(Icons.shield_rounded, color: Colors.white, size: size * 0.58),
          Padding(
            padding: EdgeInsets.only(top: size * 0.02),
            child: Icon(Icons.add_rounded, color: AppColors.primary, size: size * 0.28),
          ),
        ],
      ),
    );
  }
}

class MyOdWordmark extends StatelessWidget {
  final double logoSize;
  const MyOdWordmark({super.key, this.logoSize = 36});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        MyOdLogo(size: logoSize, radius: logoSize * 0.3),
        SizedBox(width: logoSize * 0.28),
        Text(
          'My OD',
          style: TextStyle(
            fontFamily: AppTypography.headingFont,
            fontSize: 18,
            fontWeight: FontWeight.w700,
            color: AppColors.onSurface,
          ),
        ),
      ],
    );
  }
}
