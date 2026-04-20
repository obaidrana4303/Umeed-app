import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/glass_card.dart';
import 'package:umeed_app/core/widgets/modern_button.dart';

import '../plant/view.dart';
import '../startup/logic.dart';
import 'logic.dart';
import 'widgets/bento_stats.dart';
import 'widgets/quick_actions_row.dart';
import 'widgets/theme_shifter.dart';

class HomePage extends StatelessWidget {
  HomePage({Key? key}) : super(key: key);

  final StartupLogic controller = Get.find<StartupLogic>();
  static final DarkAppColors _darkColors = DarkAppColors();
  static final LightAppColors _lightColors = LightAppColors();
  final HomeLogic logic = Get.put(HomeLogic());

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = controller.isSwitched.value;
      final BaseAppColors colors = isDark ? _darkColors : _lightColors;

      return Scaffold(
        backgroundColor: colors.bg,
        body: Stack(
          children: [
            // --- AMBIENT BACKGROUND GLOW (Optimized) ---
            Positioned(
              top: -100,
              left: -100,
              child: Container(
                width: 300,
                height: 300,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      colors.blobColor.withValues(alpha: 0.15),
                      colors.blobColor.withValues(alpha: 0.05),
                      colors.blobColor.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),
            Positioned(
              top: MediaQuery.of(context).size.height * 0.4,
              right: -100,
              child: Container(
                width: 250,
                height: 250,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      colors.blobColor.withValues(alpha: 0.1),
                      colors.blobColor.withValues(alpha: 0.03),
                      colors.blobColor.withValues(alpha: 0.0),
                    ],
                    stops: const [0.0, 0.5, 1.0],
                  ),
                ),
              ),
            ),

            // --- SCROLLABLE CONTENT ---
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                    left: 24, right: 24, top: 60, bottom: 120),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(colors, isDark),
                    const SizedBox(height: 32),
                    _buildBentoStats(colors),
                    if (!logic.isOrganizer) ...[
                    const SizedBox(height: 16),
                    ModernButton(
                      text: "Plant a Tree",
                      colors: colors,
                      icon: Icons.arrow_forward,
                      onTap: () => Get.to(() => PlantPage()),
                    ),
                    ],
                    const SizedBox(height: 32),
                    QuickActionsRow(colors: colors),
                    const SizedBox(height: 32),
                    if (!logic.isOrganizer)
                    _buildTaskList(colors, isDark)
                    else
                    _buildOrganizerSection(colors, isDark),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildHeader(BaseAppColors colors, bool isDark) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                logic.greeting,
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.5,
                  color: colors.textSecondary.withValues(alpha: 0.8),
                ),
              ),
              const SizedBox(height: 4),
              Obx(() {
                final fullName = logic.userName.value;
                final nameParts = fullName.split(' ');
                final firstName = nameParts.isNotEmpty ? nameParts.first : '';
                final lastName =
                    nameParts.length > 1 ? nameParts.sublist(1).join(' ') : '';

                return RichText(
                  overflow: TextOverflow.ellipsis,
                  text: TextSpan(
                    children: [
                      TextSpan(
                        text: "$firstName ",
                        style: GoogleFonts.outfit(
                          fontSize: 32,
                          fontWeight: FontWeight.w600,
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
        ),
        Row(
          children: [
            // Theme Toggle
            // Theme Toggle
            ThemeShifter(
              colors: colors,
              isDark: isDark,
              onToggle: () => controller.isSwitched.toggle(),
            ),
            const SizedBox(width: 12),
            // Notification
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

  Widget _buildBentoStats(BaseAppColors colors) {
    return BentoStats(colors: colors);
  }

  Widget _buildTaskList(BaseAppColors colors, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "UP NEXT",
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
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
                          fontWeight: FontWeight.w500,
                          color: colors.text,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              "Needs 5L water",
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 12,
                                color: colors.textSecondary,
                              ),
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
                              fontWeight: FontWeight.w600,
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

  Widget _buildOrganizerSection(BaseAppColors colors, bool isDark) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              "ACTIVE CAMPAIGNS",
              style: GoogleFonts.inter(
                fontSize: 12,
                fontWeight: FontWeight.w800,
                color: colors.textSecondary,
                letterSpacing: 1.2,
              ),
            ),
            GestureDetector(
              onTap: () => Get.toNamed('organizer_campaigns'),
              child: Text(
                "View All",
                style: GoogleFonts.inter(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: colors.accent,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Obx(() {
          if (logic.activeCampaigns.isEmpty) {
            return GlassCard(
              colors: colors,
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(vertical: 40),
              child: Center(
                child: Column(
                  children: [
                    Icon(Icons.campaign_outlined, size: 48, color: colors.textSecondary.withValues(alpha: 0.3)),
                    const SizedBox(height: 16),
                    Text(
                      "No active campaigns yet.",
                      style: GoogleFonts.inter(color: colors.textSecondary, fontSize: 13),
                    ),
                  ],
                ),
              ),
            );
          }
          return Column(
            children: logic.activeCampaigns.map((campaign) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildCampaignCard(campaign, colors, isDark),
            )).toList(),
          );
        }),
      ],
    );
  }

  Widget _buildCampaignCard(dynamic campaign, BaseAppColors colors, bool isDark) {
    return GlassCard(
      colors: colors,
      borderRadius: 24,
      padding: const EdgeInsets.all(16),
      onTap: () => Get.toNamed('campaign_details', arguments: campaign.campaignID),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.stars_rounded, color: colors.accent, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  campaign.campaignName,
                  style: GoogleFonts.outfit(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: colors.text,
                    letterSpacing: -0.2,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Icon(Icons.location_on_outlined, size: 14, color: colors.textSecondary),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        campaign.location,
                        style: GoogleFonts.inter(
                          fontSize: 12,
                          color: colors.textSecondary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "Goal",
                style: GoogleFonts.inter(
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                  color: colors.textSecondary,
                ),
              ),
              Text(
                "${campaign.plantingGoal}",
                style: GoogleFonts.outfit(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: colors.accent,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
