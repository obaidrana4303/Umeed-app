import 'package:flutter/material.dart';

import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/glass_card.dart';

class HomeHeader extends StatelessWidget {
  final BaseAppColors colors;
  final bool isDark;
  final VoidCallback onThemeToggle;
  final String userName;
  final String greeting;

  const HomeHeader({
    Key? key,
    required this.colors,
    required this.isDark,
    required this.onThemeToggle,
    required this.userName,
    required this.greeting,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              greeting,
              style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: colors.textSecondary.withValues(alpha: 0.8),
              ),
            ),
            const SizedBox(height: 4),
            Builder(builder: (context) {
              final nameParts = userName.split(' ');
              final firstName = nameParts.isNotEmpty ? nameParts.first : '';
              final lastName =
                  nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

              return RichText(
                text: TextSpan(
                  children: [
                    TextSpan(
                      text: "$firstName ",
                      style: GoogleFonts.outfit(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: colors.text,
                      ),
                    ),
                    if (lastName.isNotEmpty)
                      TextSpan(
                        text: lastName,
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w300,
                          color: colors.text.withValues(alpha: 0.8),
                        ),
                      ),
                  ],
                ),
              );
            }),
          ],
        ),
        Row(
          children: [
            GlassCard(
              colors: colors,
              borderRadius: 50,
              padding: const EdgeInsets.all(12),
              onTap: onThemeToggle,
              child: Icon(
                isDark ? Icons.wb_sunny_rounded : Icons.nightlight_round,
                color: colors.text,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Stack(
              children: [
                GlassCard(
                  colors: colors,
                  borderRadius: 50,
                  padding: const EdgeInsets.all(12),
                  onTap: () {},
                  child: Icon(
                    Icons.notifications_outlined,
                    color: colors.text,
                    size: 20,
                  ),
                ),
                Positioned(
                  top: 14,
                  right: 14,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}
