import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../core/themes/app_colors.dart';
import '../../core/widgets/custom_button.dart';
import '../../core/widgets/custom_input.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umeed_app/features/edit_profile/logic.dart';
import '../startup/logic.dart';

class EditProfilePage extends StatelessWidget {
  const EditProfilePage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final EditProfileLogic logic = Get.put(EditProfileLogic());
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    void showImagePickerOptions() {
      Get.bottomSheet(
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: controller.isSwitched.value
                ? darkColors.panel
                : lightColors.panel,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Camera'),
                onTap: () => logic.pickImage(ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library),
                title: const Text('Gallery'),
                onTap: () => logic.pickImage(ImageSource.gallery),
              ),
            ],
          ),
        ),
      );
    }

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
            'Edit Profile',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: controller.isSwitched.value
                  ? darkColors.text
                  : lightColors.text,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          leading: IconButton(
            icon: Icon(Icons.arrow_back,
                color: controller.isSwitched.value
                    ? darkColors.text
                    : lightColors.text),
            onPressed: () => Get.back(),
          ),
          elevation: 0,
        ),
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Profile Picture Section
              Center(
                child: GestureDetector(
                  onTap: showImagePickerOptions,
                  child: Stack(
                    children: [
                      Container(
                        width: 120,
                        height: 120,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: controller.isSwitched.value
                              ? darkColors.accent
                              : lightColors.accent,
                          image: logic.selectedImage.value != null
                              ? DecorationImage(
                                  image: FileImage(logic.selectedImage.value!),
                                  fit: BoxFit.cover,
                                )
                              : (logic.userController.user?.photoUrl != null
                                  ? DecorationImage(
                                      image: NetworkImage(
                                          logic.userController.user!.photoUrl!),
                                      fit: BoxFit.cover,
                                    )
                                  : null),
                        ),
                        child: (logic.selectedImage.value == null &&
                                logic.userController.user?.photoUrl == null)
                            ? Center(
                                child: Text(
                                  (logic.userController.user?.name
                                              ?.isNotEmpty ==
                                          true
                                      ? logic.userController.user!.name![0]
                                          .toUpperCase()
                                      : 'U'),
                                  style: TextStyle(
                                    fontSize: 48,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    fontFamily: GoogleFonts.inter().fontFamily,
                                  ),
                                ),
                              )
                            : null,
                      ),
                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: controller.isSwitched.value
                                ? darkColors.accent2
                                : lightColors.accent2,
                          ),
                          child: logic.isLoading.value &&
                                  logic.selectedImage.value != null
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Name Field
              CustomInput(
                label: 'Full Name',
                hint: 'Enter your name',
                controller: logic.nameController,
              ),
              const SizedBox(height: 20),

              // Email Field (Read Only)
              CustomInput(
                label: 'Email',
                hint: 'email@example.com',
                controller: logic.emailController,
                readOnly: true, // Email usually shouldn't be edited easily here
              ),
              const SizedBox(height: 20),

              // Phone Field
              CustomInput(
                label: 'Phone',
                hint: '+92 300 1234567',
                controller: logic.phoneController,
                keyboardType: TextInputType.phone,
              ),
              const SizedBox(height: 32),

              // Save Button
              Obx(
                () => logic.isLoading.value
                    ? const Center(child: CircularProgressIndicator())
                    : CustomButton(
                        text: 'Save Changes',
                        // icon: '💾', // Removed to fix type error if icon is strict, or assume it's String? based on previous checks
                        onPressed: logic.saveChanges,
                        type: ButtonType.primary,
                        width: double.infinity,
                      ),
              ),
            ],
          ),
        ),
      );
    });
  }
}
