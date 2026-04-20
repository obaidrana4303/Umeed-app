import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/custom_button.dart';
import 'package:umeed_app/core/widgets/custom_input.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import '../startup/logic.dart';
import 'logic.dart';

class CreateCampaignPage extends StatelessWidget {
  const CreateCampaignPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final CreateCampaignLogic logic = Get.put(CreateCampaignLogic());
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return Obx(() {
      return Scaffold(
        backgroundColor:
            controller.isSwitched.value ? darkColors.bg : lightColors.bg,
        appBar: AppBar(
          backgroundColor: controller.isSwitched.value
              ? darkColors.panel
              : lightColors.panel,
          centerTitle: true,
          title: Text(
            'Create Campaign',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: controller.isSwitched.value
                  ? darkColors.text
                  : lightColors.text,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: EdgeInsets.all(screenWidth * 0.05),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(16),
                  gradient: controller.isSwitched.value
                      ? darkColors.gradient
                      : lightColors.gradient,
                ),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: controller.isSwitched.value
                            ? darkColors.accent
                            : lightColors.accent,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Center(
                        child: Text(
                          '🌱',
                          style: TextStyle(fontSize: 32),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'New Campaign',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: controller.isSwitched.value
                                  ? darkColors.text
                                  : lightColors.text,
                              fontFamily: GoogleFonts.inter().fontFamily,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Organize a tree planting event',
                            style: TextStyle(
                              fontSize: 12,
                              color: controller.isSwitched.value
                                  ? darkColors.muted
                                  : lightColors.muted,
                              fontFamily: GoogleFonts.inter().fontFamily,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(height: screenHeight * 0.03),

              // Campaign Name
              const CustomInput(
                label: 'Campaign Name',
                hint: 'Enter campaign name',
              ),
              const SizedBox(height: 20),

              // Description
              const CustomInput(
                label: 'Description',
                hint: 'Describe your campaign',
                maxLines: 4,
              ),
              const SizedBox(height: 20),

              // Target Trees
              const CustomInput(
                label: 'Target Trees',
                hint: 'Number of trees to plant',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              // Location
              const CustomInput(
                label: 'Location',
                hint: 'Campaign location',
              ),
              const SizedBox(height: 20),

              // Date
              const CustomInput(
                label: 'Date',
                hint: 'Select date (DD/MM/YYYY)',
              ),
              const SizedBox(height: 20),

              // Time
              const CustomInput(
                label: 'Time',
                hint: 'Select time (HH:MM)',
              ),
              const SizedBox(height: 20),

              // Duration
              const CustomInput(
                label: 'Duration (hours)',
                hint: 'Campaign duration',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              // Required Volunteers
              const CustomInput(
                label: 'Required Volunteers',
                hint: 'Number of volunteers needed',
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 20),

              // Campaign Type
              Text(
                'Campaign Type',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w900,
                  color: controller.isSwitched.value
                      ? darkColors.text
                      : lightColors.text,
                  fontFamily: GoogleFonts.inter().fontFamily,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _buildTypeChip(
                    controller,
                    darkColors,
                    lightColors,
                    logic,
                    '🌳 Urban Forestry',
                    'urban',
                  ),
                  _buildTypeChip(
                    controller,
                    darkColors,
                    lightColors,
                    logic,
                    '🏞️ Reforestation',
                    'reforestation',
                  ),
                  _buildTypeChip(
                    controller,
                    darkColors,
                    lightColors,
                    logic,
                    '🌾 Community Garden',
                    'garden',
                  ),
                  _buildTypeChip(
                    controller,
                    darkColors,
                    lightColors,
                    logic,
                    '🎓 Educational',
                    'educational',
                  ),
                ],
              ),
              SizedBox(height: screenHeight * 0.04),

              // Create Button
              CustomButton(
                text: 'Create Campaign',
                icon: '✓',
                onPressed: () {
                  SnackbarUtils.showSuccess(
                    'Success',
                    'Campaign created successfully!',
                  );
                  Get.back();
                },
                type: ButtonType.primary,
                width: double.infinity,
              ),
              const SizedBox(height: 16),

              // Cancel Button
              CustomButton(
                text: 'Cancel',
                icon: '✕',
                onPressed: () {
                  Get.back();
                },
                type: ButtonType.secondary,
                width: double.infinity,
              ),
            ],
          ),
        ),
      );
    });
  }

  Widget _buildTypeChip(
    StartupLogic controller,
    DarkAppColors darkColors,
    LightAppColors lightColors,
    CreateCampaignLogic logic,
    String text,
    String type,
  ) {
    final isSelected = logic.selectedType.value == type;

    return GestureDetector(
      onTap: () {
        logic.selectedType.value = type;
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected
              ? (controller.isSwitched.value
                  ? darkColors.accent
                  : lightColors.accent)
              : (controller.isSwitched.value
                  ? darkColors.panel
                  : lightColors.panel),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected
                ? (controller.isSwitched.value
                    ? darkColors.accent
                    : lightColors.accent)
                : (controller.isSwitched.value
                    ? darkColors.accent2
                    : lightColors.accent2),
            width: 2,
          ),
        ),
        child: Text(
          text,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: isSelected
                ? Colors.white
                : (controller.isSwitched.value
                    ? darkColors.text
                    : lightColors.text),
            fontFamily: GoogleFonts.inter().fontFamily,
          ),
        ),
      ),
    );
  }
}
