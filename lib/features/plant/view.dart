import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/custom_app_bar.dart';
import 'package:umeed_app/core/widgets/custom_button.dart';
import 'package:umeed_app/core/widgets/custom_input.dart';
import 'package:umeed_app/core/controllers/theme_controller.dart';
import 'logic.dart';

class PlantPage extends StatelessWidget {
  PlantPage({Key? key}) : super(key: key);

  final PlantLogic logic = Get.put(PlantLogic());
  final ThemeController themeController = Get.find<ThemeController>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Obx(() {
      return Scaffold(
        backgroundColor:
            themeController.isDark.value ? darkColors.bg : lightColors.bg,
        appBar: const CustomAppBar(
          title: 'Plant New Tree',
          subtitle: 'Register and track',
          showBackButton: true,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Species Input
              CustomInput(
                label: 'Species',
                hint: 'e.g., Neem, Mango, Sheesham',
                controller: logic.speciesController,
              ),
              SizedBox(height: screenHeight * 0.02),

              // Location Input
              CustomInput(
                label: 'Location',
                hint: 'Zone name or address',
                controller: logic.locationController,
              ),
              SizedBox(height: screenHeight * 0.02),

              // Height Input
              CustomInput(
                label: 'Height (cm)',
                hint: 'Initial height',
                keyboardType: TextInputType.number,
                controller: logic.initialHeightController,
              ),
              SizedBox(height: screenHeight * 0.02),

              // Photo Upload
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'PHOTO',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w900,
                      color: themeController.isDark.value
                          ? darkColors.text
                          : lightColors.text,
                      fontFamily: GoogleFonts.inter().fontFamily,
                      letterSpacing: 0.5,
                    ),
                  ),
                  SizedBox(height: screenHeight * 0.01),
                  Obx(() {
                    return GestureDetector(
                      onTap: () {
                        Get.bottomSheet(
                          Container(
                            color: themeController.isDark.value
                                ? darkColors.panel
                                : lightColors.panel,
                            child: Wrap(
                              children: [
                                ListTile(
                                  leading: const Icon(Icons.camera_alt),
                                  title: const Text('Camera'),
                                  onTap: () {
                                    logic.pickImage(ImageSource.camera);
                                    Get.back();
                                  },
                                ),
                                ListTile(
                                  leading: const Icon(Icons.photo_library),
                                  title: const Text('Gallery'),
                                  onTap: () {
                                    logic.pickImage(ImageSource.gallery);
                                    Get.back();
                                  },
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                      child: Container(
                        height: screenHeight * 0.2,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: themeController.isDark.value
                                ? darkColors.accent2
                                : lightColors.accent2,
                            width: 2,
                            style: BorderStyle.solid,
                          ),
                          color: themeController.isDark.value
                              ? darkColors.panel
                              : lightColors.panel,
                          image: logic.selectedImage.value != null
                              ? DecorationImage(
                                  image: FileImage(logic.selectedImage.value!),
                                  fit: BoxFit.cover,
                                )
                              : null,
                        ),
                        child: logic.selectedImage.value == null
                            ? Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Text(
                                      '📷',
                                      style: TextStyle(fontSize: 40),
                                    ),
                                    SizedBox(height: screenHeight * 0.01),
                                    Text(
                                      'Tap to upload photo',
                                      style: TextStyle(
                                        fontSize: 14,
                                        color: themeController.isDark.value
                                            ? darkColors.muted
                                            : lightColors.muted,
                                        fontFamily:
                                            GoogleFonts.inter().fontFamily,
                                      ),
                                    ),
                                  ],
                                ),
                              )
                            : null,
                      ),
                    );
                  }),
                ],
              ),
              SizedBox(height: screenHeight * 0.03),

              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: Obx(() => logic.isLoading.value
                        ? const Center(child: CircularProgressIndicator())
                        : CustomButton(
                            text: 'Register',
                            onPressed: logic.savePlantingRecord,
                            type: ButtonType.primary,
                          )),
                  ),
                  SizedBox(width: screenWidth * 0.03),
                  Expanded(
                    child: CustomButton(
                      text: 'Cancel',
                      onPressed: () => Get.back(),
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
}
