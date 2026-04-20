import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/custom_app_bar.dart';
import 'package:umeed_app/core/widgets/custom_button.dart';
import 'package:umeed_app/core/widgets/progress_bar.dart';
import '../startup/logic.dart';
import 'logic.dart';

class TreeDetailsPage extends StatelessWidget {
  TreeDetailsPage({Key? key}) : super(key: key);

  final TreeDetailsLogic logic = Get.put(TreeDetailsLogic());
  final StartupLogic controller = Get.find<StartupLogic>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Obx(() {
      return Scaffold(
        backgroundColor:
            controller.isSwitched.value ? darkColors.bg : lightColors.bg,
        appBar: CustomAppBar(
          title: logic.currentTree.value?.name ?? 'Tree Details',
          subtitle: 'Registered ${logic.currentTree.value?.registeredDate ?? '...'}',
          showBackButton: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Tree Photo Placeholder
              Container(
                height: screenHeight * 0.25,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  color: controller.isSwitched.value
                      ? darkColors.panel
                      : lightColors.panel,
                  border: Border.all(
                    color: controller.isSwitched.value
                        ? darkColors.accent2
                        : lightColors.accent2,
                    width: 2,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Text(
                        '🌳',
                        style: TextStyle(fontSize: 60),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Tree Photo',
                        style: TextStyle(
                          fontSize: 14,
                          color: controller.isSwitched.value
                              ? darkColors.muted
                              : lightColors.muted,
                          fontFamily: GoogleFonts.inter().fontFamily,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Status Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Status',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: controller.isSwitched.value
                            ? darkColors.text
                            : lightColors.text,
                        fontFamily: GoogleFonts.inter().fontFamily,
                      ),
                    ),
                    const SizedBox(height: 12),
                    _buildStatusRow(
                        'Health', '✓ ${logic.currentTree.value?.healthStatus ?? 'Healthy'}', const Color(0xFF10b981)),
                    _buildStatusRow('Height', '${logic.currentTree.value?.heightCm ?? 0} cm', null),
                    _buildStatusRow('Age', '${logic.currentTree.value?.ageDays ?? 0} days', null),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // CO₂ Absorbed Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CO₂ Absorbed',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: controller.isSwitched.value
                            ? darkColors.text
                            : lightColors.text,
                        fontFamily: GoogleFonts.inter().fontFamily,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Total',
                          style: TextStyle(
                            fontSize: 12,
                            color: controller.isSwitched.value
                                ? darkColors.muted
                                : lightColors.muted,
                            fontFamily: GoogleFonts.inter().fontFamily,
                          ),
                        ),
                        Text(
                          '${logic.currentTree.value?.co2Absorbed ?? 0} kg',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: controller.isSwitched.value
                                ? darkColors.accent
                                : lightColors.accent,
                            fontFamily: GoogleFonts.inter().fontFamily,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const CustomProgressBar(progress: 0.35),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Care Log Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Care Log',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: controller.isSwitched.value
                            ? darkColors.text
                            : lightColors.text,
                        fontFamily: GoogleFonts.inter().fontFamily,
                      ),
                    ),
                    const SizedBox(height: 12),
                    ...logic.careLog.map((activity) => Column(
                      children: [
                        _buildCareLogItem('✓ ${activity.action}', activity.timeAgo),
                        const SizedBox(height: 8),
                      ],
                    )).toList(),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: CustomButton(
                      text: 'Log Care',
                      icon: '📝',
                      onPressed: () => logic.logCare('Watered'),
                      type: ButtonType.secondary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: CustomButton(
                      text: 'Remove',
                      icon: '🗑',
                      onPressed: () {
                        Get.defaultDialog(
                          title: 'Remove Tree',
                          middleText:
                              'Are you sure you want to remove this tree?',
                          textConfirm: 'Yes',
                          textCancel: 'No',
                          confirmTextColor: Colors.white,
                          onConfirm: () => logic.removeTree(),
                        );
                      },
                      type: ButtonType.ghost,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildStatusRow(String label, String value, Color? valueColor) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(
            color: controller.isSwitched.value
                ? darkColors.accent2.withValues(alpha: 0.2)
                : lightColors.accent2.withValues(alpha: 0.2),
          ),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Flexible(
            // Wrapped in Flexible
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: controller.isSwitched.value
                    ? darkColors.muted
                    : lightColors.muted,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: valueColor ??
                  (controller.isSwitched.value
                      ? darkColors.text
                      : lightColors.text),
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareLogItem(String activity, String time) {
    return Text(
      '$activity • $time',
      overflow: TextOverflow.ellipsis,
      maxLines: 1,
      style: TextStyle(
        fontSize: 12,
        color:
            controller.isSwitched.value ? darkColors.muted : lightColors.muted,
        fontFamily: GoogleFonts.inter().fontFamily,
      ),
    );
  }
}
