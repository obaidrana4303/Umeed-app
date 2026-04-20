import 'package:flutter/material.dart';

abstract class BaseAppColors {
  Color get panel;
  Color get bg;
  Color get text;
  Color get textSecondary;
  Color get textAccent;
  Color get muted;
  Color get accent;
  Color get accent2;
  Color get surface;
  Color get glassCard;
  Color get glassBorder;
  Color get blobColor;
  LinearGradient get gradient;
}

class LightAppColors implements BaseAppColors {
  @override
  Color panel = const Color(0xFFFFFFFF);
  @override
  Color bg = const Color(0xFFF7F5F2); // Soil Theme layout
  @override
  Color text = const Color(0xFF3D2D24); // Primary Text
  @override
  Color textSecondary = const Color(0xFF8A7A70);
  @override
  Color textAccent = const Color(0xFF8D6E63);
  @override
  Color muted = const Color(0xFF8A7A70);
  @override
  Color accent = const Color(0xFF5D4037); // Darker Brown for better visibility
  @override
  Color accent2 = const Color(0xFFA1887F);
  @override
  Color surface = const Color(0xFFFFFFFF);
  @override
  Color glassCard = const Color(0xFFFFFFFF).withValues(alpha: 0.7);
  @override
  Color glassBorder = const Color(0xFFFFFFFF).withValues(alpha: 0.4);
  @override
  Color blobColor = const Color(0xFFA1887F);

  @override
  LinearGradient gradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFFF7F5F2),
      Color(0xFFF0ECE6),
      Color(0xFFEBE5DE),
    ],
  );
}

class DarkAppColors implements BaseAppColors {
  @override
  Color panel = const Color(0xFF1A2E26);
  @override
  Color bg = const Color(0xFF08120E); // Forest Theme Background
  @override
  Color text = const Color(0xFFF2F5F3);
  @override
  Color textSecondary = const Color(0xFF8CA395);
  @override
  Color textAccent = const Color(0xFF4ADE80);
  @override
  Color muted = const Color(0xFF8CA395);
  @override
  Color accent = const Color(0xFF4ADE80); // Neon Green
  @override
  Color accent2 = const Color(0xFF22C55E);
  @override
  Color surface = const Color(0xFF1A2E26);
  @override
  Color glassCard = const Color(0xFF1A2E26).withValues(alpha: 0.6);
  @override
  Color glassBorder = const Color(0xFFFFFFFF).withValues(alpha: 0.05);
  @override
  Color blobColor = const Color(0xFF4ADE80);

  @override
  LinearGradient gradient = const LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [
      Color(0xFF08120E),
      Color(0xFF0A1A14),
      Color(0xFF051F15),
    ],
  );
}
