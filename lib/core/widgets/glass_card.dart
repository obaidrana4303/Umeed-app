import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:umeed_app/core/themes/app_colors.dart';

class GlassCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final BaseAppColors colors;
  final double borderRadius;

  const GlassCard({
    Key? key,
    required this.child,
    required this.colors,
    this.padding = const EdgeInsets.all(16.0),
    this.onTap,
    this.borderRadius = 28.0,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            padding: padding,
            decoration: BoxDecoration(
              color: colors.glassCard,
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                color: colors.glassBorder,
                width: 1.0,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 10,
                  spreadRadius: 0,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
