import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/custom_button.dart';
import 'package:umeed_app/core/widgets/custom_input.dart';
import 'package:umeed_app/features/startup/logic.dart';

class CampaignForm extends StatelessWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController locationController;
  final TextEditingController goalController;
  final Rxn<DateTime> startDate;
  final Rxn<DateTime> endDate;
  final RxString selectedStatus;
  final List<String> statusOptions;
  final RxBool isLoading;
  final VoidCallback onSubmit;
  final Function(BuildContext) onPickStartDate;
  final Function(BuildContext) onPickEndDate;
  final String submitButtonText;

  const CampaignForm({
    Key? key,
    required this.formKey,
    required this.nameController,
    required this.locationController,
    required this.goalController,
    required this.startDate,
    required this.endDate,
    required this.selectedStatus,
    required this.statusOptions,
    required this.isLoading,
    required this.onSubmit,
    required this.onPickStartDate,
    required this.onPickEndDate,
    this.submitButtonText = 'Publish Campaign',
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();

    return Obx(() {
      return Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CustomInput(
              label: 'Campaign Name',
              hint: 'Enter campaign name',
              controller: nameController,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            CustomInput(
              label: 'Location',
              hint: 'e.g. City Park',
              controller: locationController,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildDatePicker(
                    context,
                    'Start Date',
                    startDate,
                    () => onPickStartDate(context),
                    controller,
                    darkColors,
                    lightColors,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildDatePicker(
                    context,
                    'End Date',
                    endDate,
                    () => onPickEndDate(context),
                    controller,
                    darkColors,
                    lightColors,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            CustomInput(
              label: 'Planting Goal',
              hint: 'Number of trees',
              keyboardType: TextInputType.number,
              controller: goalController,
              validator: (v) => v!.isEmpty ? 'Required' : null,
            ),
            const SizedBox(height: 16),
            Text(
              'Status',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: controller.isSwitched.value
                    ? darkColors.text
                    : lightColors.text,
                fontFamily: GoogleFonts.inter().fontFamily,
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                color: controller.isSwitched.value
                    ? darkColors.panel
                    : lightColors.panel,
                border: Border.all(
                  color: controller.isSwitched.value
                      ? darkColors.muted.withValues(alpha: 0.2)
                      : lightColors.muted.withValues(alpha: 0.2),
                ),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: selectedStatus.value,
                  isExpanded: true,
                  dropdownColor: controller.isSwitched.value
                      ? darkColors.panel
                      : lightColors.panel,
                  items: statusOptions.map((String value) {
                    return DropdownMenuItem<String>(
                      value: value,
                      child: Text(
                        value,
                        style: TextStyle(
                          color: controller.isSwitched.value
                              ? darkColors.text
                              : lightColors.text,
                        ),
                      ),
                    );
                  }).toList(),
                  onChanged: (newValue) {
                    selectedStatus.value = newValue!;
                  },
                ),
              ),
            ),
            const SizedBox(height: 24),
            CustomButton(
              text: submitButtonText,
              onPressed: isLoading.value ? () {} : onSubmit,
              width: double.infinity,
              type: ButtonType.primary,
            ),
            if (isLoading.value)
              const Padding(
                padding: EdgeInsets.only(top: 16.0),
                child: Center(child: CircularProgressIndicator()),
              ),
          ],
        ),
      );
    });
  }

  Widget _buildDatePicker(
    BuildContext context,
    String label,
    Rxn<DateTime> date,
    VoidCallback onTap,
    StartupLogic controller,
    DarkAppColors darkColors,
    LightAppColors lightColors,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: controller.isSwitched.value
                ? darkColors.text
                : lightColors.text,
            fontFamily: GoogleFonts.inter().fontFamily,
          ),
        ),
        const SizedBox(height: 8),
        GestureDetector(
          onTap: onTap,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              color: controller.isSwitched.value
                  ? darkColors.panel
                  : lightColors.panel,
              border: Border.all(
                color: controller.isSwitched.value
                    ? darkColors.muted.withValues(alpha: 0.2)
                    : lightColors.muted.withValues(alpha: 0.2),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 16,
                  color: controller.isSwitched.value
                      ? darkColors.muted
                      : lightColors.muted,
                ),
                const SizedBox(width: 8),
                Text(
                  date.value != null
                      ? date.value.toString().split(' ')[0]
                      : 'Select Date',
                  style: TextStyle(
                    fontSize: 14,
                    color: controller.isSwitched.value
                        ? darkColors.text
                        : lightColors.text,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
