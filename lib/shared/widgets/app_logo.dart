import 'package:flutter/material.dart';
import '../../core/theme/app_colors.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool elevated;

  const AppLogo({
    super.key,
    this.size = 96,
    this.elevated = true,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(size * 0.22),
        boxShadow: elevated
            ? [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.24),
                  blurRadius: size * 0.24,
                  offset: Offset(0, size * 0.1),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        'assets/android/playstore-icon.png',
        fit: BoxFit.cover,
      ),
    );
  }
}
