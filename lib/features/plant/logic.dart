import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:umeed_app/data/models/planting_record_model.dart';
import 'package:umeed_app/data/models/campaign_model.dart';
import 'package:umeed_app/data/services/activity_logger_service.dart';
import 'package:umeed_app/data/services/dashboard_sync_service.dart';
import 'package:umeed_app/features/smart_map/logic.dart';

class PlantLogic extends GetxController {
  final UserController userController = Get.find<UserController>();

  // Form controllers
  final TextEditingController speciesController = TextEditingController();
  final TextEditingController locationController = TextEditingController();
  final TextEditingController initialHeightController = TextEditingController();
  final TextEditingController notesController = TextEditingController();

  // State
  final Rx<File?> selectedImage = Rx<File?>(null);
  final ImagePicker _picker = ImagePicker();
  var isLoading = false.obs;

  // New: Health Status selection
  final RxString healthStatus = 'Healthy'.obs;

  // New: Campaign Selection
  final RxList<CampaignModel> activeCampaigns = <CampaignModel>[].obs;
  final RxnString selectedCampaignId = RxnString(null);
  final RxnString selectedCampaignName = RxnString(null);

  @override
  void onInit() {
    super.onInit();
    fetchActiveCampaigns();
  }

  @override
  void onClose() {
    speciesController.dispose();
    locationController.dispose();
    initialHeightController.dispose();
    notesController.dispose();
    super.onClose();
  }

  Future<void> fetchActiveCampaigns() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('campaigns')
          .where('status', isEqualTo: 'Active')
          .get();

      activeCampaigns.value = snapshot.docs
          .map((doc) => CampaignModel.fromMap({...doc.data(), 'campaignID': doc.id}))
          .toList();
      
      debugPrint('WAVE: Fetched ${activeCampaigns.length} active campaigns');
    } catch (e) {
      debugPrint('WAVE_ERROR: Failed to fetch campaigns: $e');
    }
  }

  Future<void> pickImage(ImageSource source) async {
    try {
      final XFile? image =
          await _picker.pickImage(source: source, imageQuality: 80);
      if (image != null) {
        selectedImage.value = File(image.path);
      }
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to pick image: $e');
    }
  }

  void clearImage() {
    selectedImage.value = null;
  }

  Future<bool> savePlantingRecord() async {
    // Basic validation
    if (speciesController.text.trim().isEmpty) {
      SnackbarUtils.showError('Validation Error', 'Please enter species name');
      return false;
    }
    if (locationController.text.trim().isEmpty) {
      SnackbarUtils.showError('Validation Error', 'Please enter location');
      return false;
    }
    if (initialHeightController.text.trim().isEmpty) {
      SnackbarUtils.showError(
          'Validation Error', 'Please enter initial height');
      return false;
    }

    final height = double.tryParse(initialHeightController.text.trim());
    if (height == null || height <= 0) {
      SnackbarUtils.showError(
          'Validation Error', 'Please enter a valid height');
      return false;
    }

    isLoading.value = true;
    try {
      double lat, lon;

      // STEP 1: Determine Coordinates
      if (Get.isRegistered<SmartMapLogic>() &&
          Get.find<SmartMapLogic>().selectedPlantingLocation.value != null) {
        final pos = Get.find<SmartMapLogic>().selectedPlantingLocation.value!;
        lat = pos.latitude;
        lon = pos.longitude;
        debugPrint('UI: Using selected map position ($lat, $lon)');
      } else {
        // Fallback to manual GPS if no map selection
        debugPrint('UI: No map selection; checking GPS permission...');
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
          if (permission == LocationPermission.denied) {
            SnackbarUtils.showError(
                'Permission Denied', 'Location permission required.');
            isLoading.value = false;
            return false;
          }
        }

        final Position position = await Geolocator.getCurrentPosition(
          locationSettings:
              const LocationSettings(accuracy: LocationAccuracy.high),
        );
        lat = position.latitude;
        lon = position.longitude;
      }

      // STEP 2: Handle Proof of Planting (Firebase Storage)
      String photoUrl = '';
      if (selectedImage.value != null) {
        final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';
        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final storageRef = FirebaseStorage.instance
            .ref()
            .child('plant_photos/$uid/$timestamp.jpg');

        debugPrint('WAVE: Starting photo upload to: ${storageRef.fullPath}');

        // We explicitly await the upload task to completion
        final UploadTask uploadTask = storageRef.putFile(
          selectedImage.value!,
          SettableMetadata(contentType: 'image/jpeg'),
        );

        final TaskSnapshot snapshot = await uploadTask;

        if (snapshot.state == TaskState.success) {
          debugPrint('WAVE: Upload success. Verifying record accessibility...');

          // Retry loop for getDownloadURL to handle eventual consistency
          // Sometimes Firebase Storage takes a brief moment after upload
          // before the object is fully available for download URL generation.
          int retryCount = 0;
          const maxRetries = 3;
          while (retryCount < maxRetries) {
            try {
              photoUrl = await storageRef.getDownloadURL();
              break;
            } catch (e) {
              retryCount++;
              debugPrint('WAVE: getDownloadURL attempt $retryCount failed: $e');
              if (retryCount >= maxRetries) rethrow;
              await Future.delayed(const Duration(seconds: 1));
            }
          }
          debugPrint('WAVE: Photo finalized. URL: $photoUrl');
        } else {
          throw FirebaseException(
            plugin: 'firebase_storage',
            code: 'upload-failed',
            message: 'Upload task completed with state: ${snapshot.state}',
          );
        }
      }

      // STEP 3: Save to Firestore
      final uid = FirebaseAuth.instance.currentUser?.uid ?? 'anonymous';

      final record = PlantingRecordModel(
        recordID: '', // ID is auto-generated by .add()
        userId: uid,
        species: speciesController.text.trim(),
        locationName: locationController.text.trim(),
        initialHeight: height,
        latitude: lat,
        longitude: lon,
        datePlanted: DateTime.now(),
        photoUrl: photoUrl.isNotEmpty ? photoUrl : null,
        verificationStatus: 'Pending',
        isAlive: healthStatus.value != 'Dead',
        healthStatus: healthStatus.value,
        additionalNotes: notesController.text.trim(),
        campaignId: selectedCampaignId.value,
        underWhichCampaign: selectedCampaignName.value,
      );

      debugPrint('WAVE: Saving record to Firestore...');
      await FirebaseFirestore.instance
          .collection('planting_records')
          .add(record.toMap());

      SnackbarUtils.showSuccess('Success', 'Record saved to your impact map!');

      // Log Activity
      ActivityLoggerService.instance.logActivity(
        'tree_planted',
        metadata: {
          'species': speciesController.text,
          'location': locationController.text,
        },
      );

      // Trigger Dashboard Sync (Optimistic & Background)
      final userId = userController.user?.uid ?? FirebaseAuth.instance.currentUser?.uid;
      if (userId != null) {
        DashboardSyncService.instance.syncOnTreeUploaded(userId, {
          'species': speciesController.text,
          'plantedDate': DateTime.now().toIso8601String(),
        });
      }

      // Reset form
      speciesController.clear();
      locationController.clear();
      initialHeightController.clear();
      notesController.clear();
      selectedImage.value = null;
      healthStatus.value = 'Healthy';
      selectedCampaignId.value = null;
      selectedCampaignName.value = null;

      // Handle UI flow dismissal
      if (Get.currentRoute == '/PlantPage' ||
          (Get.isRegistered<SmartMapLogic>() &&
              !Get.find<SmartMapLogic>().isPlantingModeActive.value)) {
        Get.back();
      }

      return true;
    } catch (e) {
      debugPrint('WAVE_ERROR: Fail at save: $e');
      SnackbarUtils.showError('Storage Error', 'Failed to save record: $e');
      return false;
    } finally {
      isLoading.value = false;
    }
  }
}
