import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:umeed_app/data/models/campaign_model.dart';

class OrganizerCampaignsLogic extends GetxController {
  var myCampaigns = <CampaignModel>[].obs;
  var isLoading = false.obs;

  // Edit Form Controllers
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final goalController = TextEditingController();
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  var selectedStatus = 'Upcoming'.obs;
  var isEditing = false.obs;
  String? editingCampaignId;

  final List<String> statusOptions = ['Upcoming', 'Active', 'Completed'];

  @override
  void onInit() {
    super.onInit();
    loadMyCampaigns();
  }

  @override
  void onClose() {
    nameController.dispose();
    locationController.dispose();
    goalController.dispose();
    super.onClose();
  }

  Future<void> loadMyCampaigns() async {
    isLoading.value = true;
    try {
      final userController = Get.find<UserController>();
      final uid = userController.user?.uid;

      if (uid == null) {
        isLoading.value = false;
        return;
      }

      final snapshot = await FirebaseFirestore.instance
          .collection('campaigns')
          .where('createdBy', isEqualTo: uid)
          .get();

      myCampaigns.value = snapshot.docs
          .map((doc) => CampaignModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to load campaigns: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void startEditing(CampaignModel campaign) {
    isEditing.value = true;
    editingCampaignId = campaign.campaignID;

    nameController.text = campaign.campaignName;
    locationController.text = campaign.location;
    goalController.text = campaign.plantingGoal.toString();
    startDate.value = campaign.startDate;
    endDate.value = campaign.endDate;
    selectedStatus.value = campaign.status;
  }

  void cancelEditing() {
    isEditing.value = false;
    editingCampaignId = null;
    _clearForm();
  }

  void _clearForm() {
    nameController.clear();
    locationController.clear();
    goalController.clear();
    startDate.value = null;
    endDate.value = null;
    selectedStatus.value = 'Upcoming';
  }

  Future<void> updateCampaign() async {
    if (!formKey.currentState!.validate()) return;
    if (startDate.value == null || endDate.value == null) return;

    isLoading.value = true;
    try {
      final userController = Get.find<UserController>();
      final uid = userController.user?.uid ?? '';

      final updatedCampaign = CampaignModel(
        campaignID: editingCampaignId!,
        campaignName: nameController.text.trim(),
        location: locationController.text.trim(),
        startDate: startDate.value!,
        endDate: endDate.value!,
        plantingGoal: int.parse(goalController.text.trim()),
        status: selectedStatus.value,
        createdBy: uid,
      );

      await FirebaseFirestore.instance
          .collection('campaigns')
          .doc(editingCampaignId)
          .update(updatedCampaign.toMap());

      SnackbarUtils.showSuccess('Success', 'Campaign updated!');
      cancelEditing();
      loadMyCampaigns();
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to update campaign: $e');
    } finally {
      isLoading.value = false;
    }
  }

  // Date Pickers
  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );
    if (picked != null) startDate.value = picked;
  }

  Future<void> pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: endDate.value ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
    );
    if (picked != null) endDate.value = picked;
  }
}
