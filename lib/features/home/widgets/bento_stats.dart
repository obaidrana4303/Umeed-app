import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/data/services/dashboard_sync_service.dart';

class BentoStats extends StatelessWidget {
  final BaseAppColors colors;

  const BentoStats({Key? key, required this.colors}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<DashboardState>(
      valueListenable: DashboardSyncService.instance.homeState,
      builder: (context, state, _) {
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _buildStatItem(
                colors: colors,
                icon: Icons.eco_rounded,
                value: state.totalCo2.toStringAsFixed(0),
                label: "CO₂ Saved",
                unit: "kg",
                trend: "Live",
                trendColor: Colors.greenAccent,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildStatItem(
                colors: colors,
                icon: Icons.forest_rounded,
                value: state.totalTrees.toString(),
                label: "Trees Planted",
                unit: "",
                trend: "Eco",
                trendColor: Colors.limeAccent,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatItem({
    required BaseAppColors colors,
    required IconData icon,
    required String value,
    required String label,
    required String unit,
    required String trend,
    required Color trendColor,
  }) {
    return Container(
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colors is DarkAppColors
            ? const Color(0xFF0F261E) // Solid dark background
            : const Color(0xFFF8FAF9), // Solid light background
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: colors.glassBorder.withValues(alpha: 0.3),
          width: 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            spreadRadius: 0,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Header: Icon and Trend
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: colors.accent.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(50),
                ),
                child: Icon(icon, color: colors.accent, size: 24),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: colors is DarkAppColors
                      ? Colors.white.withValues(alpha: 0.08)
                      : Colors.black.withValues(alpha: 0.04),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  trend,
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: colors.text,
                  ),
                ),
              ),
            ],
          ),
          // Content: Value and Label
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    value,
                    style: GoogleFonts.outfit(
                      fontSize: 36,
                      fontWeight: FontWeight.w600,
                      color: colors.text,
                      height: 1.0,
                    ),
                  ),
                  const SizedBox(width: 6),
                  if (unit.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 2),
                      child: Text(
                        unit,
                        style: GoogleFonts.inter(
                          fontSize: 15,
                          fontWeight: FontWeight.w500,
                          color: colors.text.withValues(alpha: 0.6),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 6),
              Text(
                label.toUpperCase(),
                style: GoogleFonts.inter(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 0.8,
                  color: colors.textSecondary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
