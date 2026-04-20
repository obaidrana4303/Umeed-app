import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:get/get.dart';
import 'package:umeed_app/app/routes.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/quick_action_button.dart';

class QuickActionsRow extends StatelessWidget {
  final BaseAppColors colors;

  const QuickActionsRow({Key? key, required this.colors}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "QUICK ACCESS",
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: colors.textSecondary,
            letterSpacing: 1.0,
          ),
        ),
        const SizedBox(height: 16),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              QuickActionButton(
                icon: Icons.map_rounded,
                label: "Map",
                colors: colors,
                onTap: () => Get.toNamed(AppRoutes.smartMap),
              ),
              const SizedBox(width: 16),
              QuickActionButton(
                icon: Icons.forest_outlined,
                label: "My Trees",
                colors: colors,
                onTap: () => Get.toNamed(AppRoutes.myTrees),
              ),
              const SizedBox(width: 16),
              QuickActionButton(
                icon: Icons.bar_chart_rounded,
                label: "Analytics",
                colors: colors,
                onTap: () => Get.toNamed(AppRoutes.impact),
              ),
              const SizedBox(width: 16),
              QuickActionButton(
                icon: Icons.campaign_rounded,
                label: "Campaigns",
                colors: colors,
                onTap: () => Get.toNamed(AppRoutes.campaigns),
              ),
              // Manage Campaigns Button (Organizer Only)
              Obx(() {
                final userController = Get.find<UserController>();
                if (userController.user?.role == 'Organizer') {
                  return Row(
                    children: [
                      const SizedBox(width: 16),
                      QuickActionButton(
                        icon: Icons.edit_calendar_rounded,
                        label: "Manage",
                        colors: colors,
                        onTap: () => Get.toNamed(AppRoutes
                            .organizerCampaigns), // Route to be created
                      ),
                    ],
                  );
                }
                return const SizedBox.shrink();
              }),
            ],
          ),
        ),
      ],
    );
  }
}
