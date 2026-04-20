import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:umeed_app/data/models/campaign_model.dart';

class CampaignsLogic extends GetxController {
  // State
  var campaigns = <CampaignModel>[].obs;
  var isLoading = false.obs;
  var isOrganizer = false.obs;

  // Form Controllers
  final formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final locationController = TextEditingController();
  final goalController = TextEditingController();
  var startDate = Rxn<DateTime>();
  var endDate = Rxn<DateTime>();
  var selectedStatus = 'Upcoming'.obs;

  final List<String> statusOptions = ['Upcoming', 'Active', 'Completed'];

  @override
  void onInit() {
    super.onInit();
    _checkRole();
    loadCampaigns();
  }

  @override
  void onClose() {
    nameController.dispose();
    locationController.dispose();
    goalController.dispose();
    super.onClose();
  }

  void _checkRole() {
    // Check if user is organizer using UserController
    try {
      if (Get.isRegistered<UserController>()) {
        final userController = Get.find<UserController>();
        // Using ever to listen to user changes
        ever(userController.rxUser, (_) {
          isOrganizer.value = userController.user?.role == 'Organizer';
        });
        // Initial check
        isOrganizer.value = userController.user?.role == 'Organizer';
      } else {
        // Fallback or wait for user controller
        isOrganizer.value = false;
      }
    } catch (e) {
      print('Error checking role: $e');
      isOrganizer.value = false;
    }
  }

  Future<void> loadCampaigns() async {
    isLoading.value = true;
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('campaigns')
          .orderBy('startDate')
          .get();

      campaigns.value = snapshot.docs
          .map((doc) => CampaignModel.fromMap(doc.data()))
          .toList();
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to load campaigns: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> createCampaign() async {
    if (!formKey.currentState!.validate()) return;
    if (startDate.value == null || endDate.value == null) {
      SnackbarUtils.showError('Error', 'Please select start and end dates');
      return;
    }

    isLoading.value = true;
    try {
      final docRef = FirebaseFirestore.instance.collection('campaigns').doc();
      final userController = Get.find<UserController>();
      final String uid = userController.user?.uid ?? '';

      final newCampaign = CampaignModel(
        campaignID: docRef.id,
        campaignName: nameController.text.trim(),
        location: locationController.text.trim(),
        startDate: startDate.value!,
        endDate: endDate.value!,
        plantingGoal: int.parse(goalController.text.trim()),
        status: selectedStatus.value,
        createdBy: uid,
      );

      await docRef.set(newCampaign.toMap());

      SnackbarUtils.showSuccess('Success', 'Campaign created!');
      _clearForm();
      loadCampaigns(); // Refresh list
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to create campaign: $e');
    } finally {
      isLoading.value = false;
    }
  }

  void _clearForm() {
    nameController.clear();
    locationController.clear();
    goalController.clear();
    startDate.value = null;
    endDate.value = null;
    selectedStatus.value = 'Upcoming';
  }

  // Date Pickers
  Future<void> pickStartDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) startDate.value = picked;
  }

  Future<void> pickEndDate(BuildContext context) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: startDate.value ?? DateTime.now(),
      firstDate: startDate.value ?? DateTime.now(),
      lastDate: DateTime(2030),
    );
    if (picked != null) endDate.value = picked;
  }
}
