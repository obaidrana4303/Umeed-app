import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';

class ModernButton extends StatelessWidget {
  final String text;
  final VoidCallback onTap;
  final BaseAppColors colors;
  final IconData? icon;
  final bool isFullWidth;

  const ModernButton({
    Key? key,
    required this.text,
    required this.onTap,
    required this.colors,
    this.icon,
    this.isFullWidth = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28),
          gradient: LinearGradient(
              colors: colors is DarkAppColors
                  ? [
                      const Color(0xFF4ADE80), // Neon Green
                      const Color(0xFF22C55E), // Solid Green
                    ]
                  : [
                      const Color(0xFF5D4037), // Dark Brown
                      const Color(0xFF3E2723), // Deep Brown
                    ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
          boxShadow: [
            BoxShadow(
              color: (colors is DarkAppColors
                      ? const Color(0xFF22C55E)
                      : const Color(0xFF5D4037))
                  .withValues(alpha: 0.3),
              blurRadius: 15,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "IMPACT",
                  style: GoogleFonts.inter(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                    color: colors is DarkAppColors
                        ? const Color(0xFF022C15)
                        : const Color(0xFFF7F5F2),
                  ),
                ),
                Text(
                  text,
                  style: GoogleFonts.outfit(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: colors is DarkAppColors
                        ? const Color(0xFF022C15)
                        : const Color(0xFFF7F5F2),
                  ),
                ),
              ],
            ),
            if (icon != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  icon,
                  color: colors is DarkAppColors
                      ? const Color(0xFF022C15)
                      : const Color(0xFFF7F5F2),
                  size: 24,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
