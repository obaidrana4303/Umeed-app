import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/widgets/custom_app_bar.dart';
import 'package:umeed_app/core/widgets/custom_button.dart';
import 'package:umeed_app/data/models/campaign_model.dart';
import '../startup/logic.dart';
import 'package:umeed_app/features/campaigns/widgets/campaign_form.dart';
import 'logic.dart';

class CampaignsPage extends StatelessWidget {
  CampaignsPage({Key? key}) : super(key: key);

  final CampaignsLogic logic = Get.put(CampaignsLogic());
  final StartupLogic controller = Get.find<StartupLogic>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      return Scaffold(
        backgroundColor:
            controller.isSwitched.value ? darkColors.bg : lightColors.bg,
        appBar: const CustomAppBar(
          title: 'Campaigns',
          subtitle: 'Join community drives',
          showBackButton: true,
        ),
        body: logic.isOrganizer.value
            ? _buildOrganizerView(context)
            : _buildParticipantView(context),
      );
    });
  }

  Widget _buildOrganizerView(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Create New Campaign',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: controller.isSwitched.value
                  ? darkColors.text
                  : lightColors.text,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          const SizedBox(height: 16),
          CampaignForm(
            formKey: logic.formKey,
            nameController: logic.nameController,
            locationController: logic.locationController,
            goalController: logic.goalController,
            startDate: logic.startDate,
            endDate: logic.endDate,
            selectedStatus: logic.selectedStatus,
            statusOptions: logic.statusOptions,
            isLoading: logic.isLoading,
            onSubmit: logic.createCampaign,
            onPickStartDate: logic.pickStartDate,
            onPickEndDate: logic.pickEndDate,
            submitButtonText: 'Publish Campaign',
          ),
        ],
      ),
    );
  }

  Widget _buildParticipantView(BuildContext context) {
    if (logic.isLoading.value) {
      return const Center(child: CircularProgressIndicator());
    }

    if (logic.campaigns.isEmpty) {
      return Center(
        child: Text(
          'No active campaigns',
          style: TextStyle(
              color: controller.isSwitched.value
                  ? darkColors.muted
                  : lightColors.muted),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: logic.campaigns.length,
      itemBuilder: (context, index) {
        final campaign = logic.campaigns[index];
        return _buildCampaignCard(campaign);
      },
    );
  }

  Widget _buildCampaignCard(CampaignModel campaign) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: controller.isSwitched.value
              ? [
                  darkColors.accent.withValues(alpha: 0.2),
                  darkColors.accent2.withValues(alpha: 0.1),
                ]
              : [
                  lightColors.accent.withValues(alpha: 0.2),
                  lightColors.accent2.withValues(alpha: 0.1),
                ],
        ),
        border: Border.all(
          color: controller.isSwitched.value
              ? darkColors.accent2
              : lightColors.accent2,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  campaign.campaignName,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: controller.isSwitched.value
                        ? darkColors.text
                        : lightColors.text,
                    fontFamily: GoogleFonts.inter().fontFamily,
                  ),
                ),
              ),
              _buildStatusBadge(campaign.status),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            '${campaign.location} • ${campaign.plantingGoal} Trees',
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              fontSize: 12,
              color: controller.isSwitched.value
                  ? darkColors.muted
                  : lightColors.muted,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Start: ${campaign.startDate.toString().split(' ')[0]}',
            style: TextStyle(
              fontSize: 12,
              color: controller.isSwitched.value
                  ? darkColors.muted
                  : lightColors.muted,
              fontFamily: GoogleFonts.inter().fontFamily,
            ),
          ),
          const SizedBox(height: 12),
          CustomButton(
            text: 'Join Campaign',
            onPressed: () {
              // Logic to join
              Get.snackbar('Joined', 'You joined ${campaign.campaignName}');
            },
            type: ButtonType.secondary,
            height: 40,
            width: double.infinity,
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    switch (status.toLowerCase()) {
      case 'active':
        color = Colors.green;
        break;
      case 'completed':
        color = Colors.blue;
        break;
      default:
        color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.2),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }
}
