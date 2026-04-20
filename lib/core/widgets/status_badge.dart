import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum BadgeType { success, warning, danger, info }

class StatusBadge extends StatelessWidget {
  final String text;
  final BadgeType type;

  const StatusBadge({
    Key? key,
    required this.text,
    required this.type,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    Color backgroundColor;
    Color textColor;

    switch (type) {
      case BadgeType.success:
        backgroundColor = const Color(0xFF10b981);
        textColor = Colors.black;
        break;
      case BadgeType.warning:
        backgroundColor = const Color(0xFFf59e0b);
        textColor = Colors.black;
        break;
      case BadgeType.danger:
        backgroundColor = const Color(0xFFef4444);
        textColor = Colors.white;
        break;
      case BadgeType.info:
        backgroundColor = const Color(0xFF64b5f6);
        textColor = Colors.black;
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: textColor,
          fontSize: 11,
          fontWeight: FontWeight.bold,
          fontFamily: GoogleFonts.inter().fontFamily,
        ),
      ),
    );
  }
}
