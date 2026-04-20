import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/glass_card.dart';

class TaskList extends StatelessWidget {
  final BaseAppColors colors;
  final bool isDark;

  const TaskList({
    Key? key,
    required this.colors,
    required this.isDark,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "UP NEXT",
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: colors.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 12),
        GlassCard(
          colors: colors,
          borderRadius: 24,
          padding: const EdgeInsets.all(4),
          child: Padding(
            padding:
                const EdgeInsets.symmetric(horizontal: 16.0, vertical: 12.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.accent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Icon(Icons.water_drop_rounded,
                      color: colors.accent, size: 20),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Water Sheesham",
                        style: GoogleFonts.inter(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Text(
                            "Needs 5L water",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              color: colors.textSecondary,
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 6),
                            child: CircleAvatar(
                              radius: 2,
                              backgroundColor:
                                  colors.textSecondary.withValues(alpha: 0.5),
                            ),
                          ),
                          Text(
                            "2:00 PM",
                            style: GoogleFonts.inter(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isDark ? Colors.white24 : Colors.black12,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Icon(Icons.check,
                        size: 18, color: colors.text.withValues(alpha: 0.5)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
