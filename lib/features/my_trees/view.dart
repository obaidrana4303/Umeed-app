import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/custom_app_bar.dart';
import 'package:umeed_app/core/widgets/custom_button.dart';
import '../startup/logic.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import '../tree_details/view.dart';
import 'logic.dart';

class MyTreesPage extends StatelessWidget {
  MyTreesPage({Key? key}) : super(key: key);

  final MyTreesLogic logic = Get.put(MyTreesLogic());
  final StartupLogic controller = Get.find<StartupLogic>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Obx(() {
      return Scaffold(
        backgroundColor:
            controller.isSwitched.value ? darkColors.bg : lightColors.bg,
        appBar: const CustomAppBar(
          title: 'My Trees',
          subtitle: 'Your forest',
          showBackButton: true,
        ),
        body: Column(
          children: [
            // Tabs
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: controller.isSwitched.value
                        ? darkColors.accent2.withValues(alpha: 0.3)
                        : lightColors.accent2.withValues(alpha: 0.3),
                  ),
                ),
              ),
              child: Row(
                children: [
                  _buildTab('All (${logic.totalCount.value})', 0),
                  SizedBox(width: screenWidth * 0.04),
                  _buildTab('Healthy (${logic.healthyCount.value})', 1),
                  SizedBox(width: screenWidth * 0.04),
                  _buildTab('Care (${logic.careCount.value})', 2),
                ],
              ),
            ),

            // Tree List
            Expanded(
              child: Obx(() {
                if (logic.isLoading.value) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (logic.filteredTrees.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.park_outlined,
                            size: 80,
                            color: controller.isSwitched.value
                                ? Colors.white12
                                : Colors.black12),
                        const SizedBox(height: 16),
                        Text(
                          'No trees found yet',
                          style: GoogleFonts.outfit(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: controller.isSwitched.value
                                ? darkColors.muted
                                : lightColors.muted,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Start your forest by planting a tree!',
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: controller.isSwitched.value
                                ? darkColors.muted.withValues(alpha: 0.5)
                                : lightColors.muted.withValues(alpha: 0.5),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: EdgeInsets.all(screenWidth * 0.04),
                  itemCount: logic.filteredTrees.length,
                  itemBuilder: (context, index) {
                    final tree = logic.filteredTrees[index];
                    return _buildTreeCard(
                      tree['name'],
                      'Registered ${tree['registeredDate']}',
                      tree['status'],
                      Color(tree['statusColor']),
                      tree['buttonText'],
                      tree['isPrimary'],
                      context,
                    );
                  },
                );
              }),
            ),
          ],
        ),
      );
    });
  }

  Widget _buildTab(String text, int index) {
    return Obx(() {
      final isActive = logic.selectedTab.value == index;
      return GestureDetector(
        onTap: () => logic.changeTab(index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isActive
                    ? (controller.isSwitched.value
                        ? darkColors.accent
                        : lightColors.accent)
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isActive
                  ? (controller.isSwitched.value
                      ? darkColors.accent
                      : lightColors.accent)
                  : (controller.isSwitched.value
                      ? darkColors.muted
                      : lightColors.muted),
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
        ),
      );
    });
  }

  Widget _buildTreeCard(
    String title,
    String date,
    String status,
    Color statusColor,
    String buttonText,
    bool isPrimary,
    BuildContext context,
  ) {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return GestureDetector(
      onTap: () => Get.to(() => TreeDetailsPage()),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          gradient: controller.isSwitched.value
              ? darkColors.gradient
              : lightColors.gradient,
          border: Border(
            left: BorderSide(
              color: statusColor,
              width: 4,
            ),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: controller.isSwitched.value
                    ? darkColors.text
                    : lightColors.text,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
            SizedBox(height: screenHeight * 0.005),
            Text(
              date,
              style: TextStyle(
                fontSize: 12,
                color: controller.isSwitched.value
                    ? darkColors.muted
                    : lightColors.muted,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
            SizedBox(height: screenHeight * 0.015),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  status,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: statusColor,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
                CustomButton(
                  width: screenWidth * 0.35, // Approx 126px
                  height: screenHeight * 0.045, // Approx 36px
                  text: buttonText,
                  onPressed: () {
                    if (isPrimary) {
                      SnackbarUtils.showSuccess(
                        'Action',
                        '$buttonText completed!',
                      );
                    } else {
                      Get.to(() => TreeDetailsPage());
                    }
                  },
                  type: isPrimary ? ButtonType.primary : ButtonType.secondary,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
