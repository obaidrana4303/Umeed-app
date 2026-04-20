import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;
  final BaseAppColors colors;

  const FloatingNavBar({
    Key? key,
    required this.currentIndex,
    required this.onTap,
    required this.colors,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      child: Container(
        height: 72, // Comfort height for static bar
        decoration: BoxDecoration(
          color: colors is DarkAppColors
              ? const Color(0xFF0F261E).withValues(alpha: 0.95)
              : const Color(0xFFFFFFFF).withValues(alpha: 0.95),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          border: Border(
            top: BorderSide(
              color: colors.glassBorder.withValues(alpha: 0.5),
              width: 1,
            ),
          ),
        ),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildNavPill(0, Icons.home_rounded, "Home"),
              _buildNavPill(1, Icons.group_rounded, "Community"),
              Container(
                width: 1,
                height: 24,
                color: colors.text.withValues(alpha: 0.1),
              ),
              _buildNavPill(2, Icons.person_rounded, "Profile"),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavPill(int index, IconData icon, String label) {
    final bool isActive = currentIndex == index;
    return GestureDetector(
      onTap: () => onTap(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color:
                  isActive ? colors.accent : colors.text.withValues(alpha: 0.6),
              size: isActive ? 26 : 24,
            ),
            if (isActive)
              Padding(
                padding: const EdgeInsets.only(top: 4.0),
                child: Text(
                  label.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: colors.accent,
                    letterSpacing: 1.0,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
