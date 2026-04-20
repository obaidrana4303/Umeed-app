import 'package:flutter/material.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/glass_card.dart';

class ThemeShifter extends StatelessWidget {
  final BaseAppColors colors;
  final bool isDark;
  final VoidCallback onToggle;

  const ThemeShifter({
    Key? key,
    required this.colors,
    required this.isDark,
    required this.onToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      colors: colors,
      borderRadius: 50,
      padding: const EdgeInsets.all(12),
      onTap: onToggle,
      child: Icon(
        isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
        color: colors.text,
        size: 20,
      ),
    );
  }
}
