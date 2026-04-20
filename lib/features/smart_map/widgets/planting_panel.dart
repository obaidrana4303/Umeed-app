import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/features/plant/logic.dart';
import 'package:umeed_app/features/smart_map/logic.dart';

class PlantingPanel extends StatefulWidget {
  final VoidCallback onDismiss;
  const PlantingPanel({Key? key, required this.onDismiss}) : super(key: key);

  @override
  State<PlantingPanel> createState() => _PlantingPanelState();
}

class _PlantingPanelState extends State<PlantingPanel>
    with SingleTickerProviderStateMixin {
  final PlantLogic plantLogic = Get.put(PlantLogic());
  final SmartMapLogic mapLogic = Get.find<SmartMapLogic>();
  
  late final AnimationController _staggerController;
  final List<Animation<double>> _staggerAnimations = [];
  final int _itemCount = 9; // Header, Species, Height, Status, Campaign, Notes, Photo, Submit, Cancel

  @override
  void initState() {
    super.initState();
    _staggerController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 900));

    for (int i = 0; i < _itemCount; i++) {
      final start = 0.1 + (i * 0.05); // 20ms-ish stagger
      _staggerAnimations.add(CurvedAnimation(
        parent: _staggerController,
        curve: Interval(start.clamp(0.0, 1.0), (start + 0.4).clamp(0.0, 1.0),
            curve: Curves.easeOutCubic),
      ));
    }
    _staggerController.forward();
    
    // Auto-fill location if coordinates available
    if (mapLogic.selectedPlantingLocation.value != null) {
      final pos = mapLogic.selectedPlantingLocation.value!;
      plantLogic.locationController.text = "${pos.latitude.toStringAsFixed(6)}, ${pos.longitude.toStringAsFixed(6)}";
    }
  }

  @override
  void dispose() {
    _staggerController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = LightAppColors(); // Using light theme for glassmorphism vibes

    return Align(
      alignment: Alignment.bottomCenter,
      child: Container(
        margin: const EdgeInsets.all(20),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(32),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
            child: Container(
              padding: const EdgeInsets.all(24),
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.8,
              ),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.75),
                borderRadius: BorderRadius.circular(32),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.5),
                  width: 0.5,
                ),
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _staggerStep(0, _buildHeader(colors)),
                    const SizedBox(height: 24),
                    _staggerStep(1, _buildInputField('Species', 'e.g. Neem, Mango', plantLogic.speciesController)),
                    const SizedBox(height: 16),
                    _staggerStep(2, _buildInputField('Initial Height (cm)', 'e.g. 50', plantLogic.initialHeightController, keyboardType: TextInputType.number)),
                    const SizedBox(height: 16),
                    _staggerStep(3, _buildHealthSelector(colors)),
                    const SizedBox(height: 16),
                    _staggerStep(4, _buildCampaignSelector(colors)),
                    const SizedBox(height: 16),
                    _staggerStep(5, _buildInputField('Additional Notes', 'e.g. Near the fence', plantLogic.notesController, maxLines: 2)),
                    const SizedBox(height: 16),
                    _staggerStep(6, _buildPhotoUploader(colors)),
                    const SizedBox(height: 24),
                    _staggerStep(7, _buildSubmitButton()),
                    const SizedBox(height: 12),
                    _staggerStep(8, _buildCancelButton()),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _staggerStep(int index, Widget child) {
    return AnimatedBuilder(
      animation: _staggerAnimations[index],
      builder: (context, _) {
        return Opacity(
          opacity: _staggerAnimations[index].value,
          child: Transform.translate(
            offset: Offset(0, 10 * (1 - _staggerAnimations[index].value)),
            child: child,
          ),
        );
      },
    );
  }

  Widget _buildHeader(LightAppColors colors) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFF10b981).withValues(alpha: 0.1),
            shape: BoxShape.circle,
          ),
          child: const Icon(Icons.park_rounded, color: Color(0xFF10b981), size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Register Planting',
                  style: GoogleFonts.outfit(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: Colors.black87)),
              Text('Secure your digital record',
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      color: Colors.black45,
                      fontWeight: FontWeight.w500)),
            ],
          ),
        ),
        IconButton(
          onPressed: widget.onDismiss,
          icon: const Icon(Icons.close_rounded, color: Colors.black26),
        )
      ],
    );
  }

  Widget _buildHealthSelector(LightAppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PLANT HEALTH',
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.black45,
                letterSpacing: 1.1)),
        const SizedBox(height: 8),
        Obx(() => Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            _healthChip('Healthy', Icons.favorite, Colors.green),
            _healthChip('Weak', Icons.eco_outlined, Colors.orange),
            _healthChip('Diseased', Icons.bug_report_outlined, Colors.red),
            _healthChip('Dead', Icons.cancel_outlined, Colors.grey),
          ],
        )),
      ],
    );
  }

  Widget _buildCampaignSelector(LightAppColors colors) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('UNDER WHICH CAMPAIGN?',
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.black45,
                letterSpacing: 1.1)),
        const SizedBox(height: 8),
        Obx(() {
          final campaigns = plantLogic.activeCampaigns;
          if (campaigns.isEmpty) {
            return Container(
              padding: const EdgeInsets.all(16),
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
              ),
              child: Text(
                'No active campaigns found',
                style: GoogleFonts.inter(fontSize: 13, color: Colors.black38),
              ),
            );
          }

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.5),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: plantLogic.selectedCampaignId.value,
                dropdownColor: Colors.white,
                hint: Text('Select Campaign (Optional)',
                    style: GoogleFonts.inter(fontSize: 14, color: Colors.black26)),
                isExpanded: true,
                icon: const Icon(Icons.keyboard_arrow_down_rounded, color: Colors.black26),
                borderRadius: BorderRadius.circular(16),
                items: [
                  DropdownMenuItem<String>(
                    value: null,
                    child: Text('None / Independent',
                        style: GoogleFonts.inter(fontSize: 14, color: Colors.black38)),
                  ),
                  ...campaigns.map((c) => DropdownMenuItem<String>(
                    value: c.campaignID,
                    child: Text(c.campaignName,
                        style: GoogleFonts.inter(fontSize: 14, color: Colors.black87)),
                  )),
                ],
                onChanged: (val) {
                  plantLogic.selectedCampaignId.value = val;
                  if (val != null) {
                    plantLogic.selectedCampaignName.value = campaigns.firstWhere((c) => c.campaignID == val).campaignName;
                  } else {
                    plantLogic.selectedCampaignName.value = null;
                  }
                },
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _healthChip(String status, IconData icon, Color color) {
    final isSelected = plantLogic.healthStatus.value == status;
    return GestureDetector(
      onTap: () => plantLogic.healthStatus.value = status,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? color.withValues(alpha: 0.15) : Colors.white.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? color.withValues(alpha: 0.5) : Colors.black.withValues(alpha: 0.05),
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: isSelected ? color : Colors.black38),
            const SizedBox(width: 6),
            Text(status,
                style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? color : Colors.black54)),
          ],
        ),
      ),
    );
  }

  Widget _buildInputField(String label, String hint, TextEditingController controller, {TextInputType keyboardType = TextInputType.text, int maxLines = 1}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label.toUpperCase(),
            style: GoogleFonts.inter(
                fontSize: 10,
                fontWeight: FontWeight.w800,
                color: Colors.black45,
                letterSpacing: 1.1)),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
          ),
          child: TextField(
            controller: controller,
            keyboardType: keyboardType,
            maxLines: maxLines,
            style: GoogleFonts.inter(fontSize: 15, color: Colors.black87),
            decoration: InputDecoration(
              hintText: hint,
              hintStyle: GoogleFonts.inter(fontSize: 15, color: Colors.black26),
              border: InputBorder.none,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPhotoUploader(LightAppColors colors) {
    return Obx(() {
      final image = plantLogic.selectedImage.value;
      return GestureDetector(
        onTap: () => _showImagePickerSubmenu(),
        child: Container(
          height: 120,
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black.withValues(alpha: 0.05)),
            image: image != null ? DecorationImage(image: FileImage(image), fit: BoxFit.cover) : null,
          ),
          child: image == null ? Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.add_a_photo_outlined, color: Color(0xFF10b981), size: 32),
              const SizedBox(height: 8),
              Text('Add Proof of Planting',
                  style: GoogleFonts.inter(
                      fontSize: 13,
                      color: const Color(0xFF10b981),
                      fontWeight: FontWeight.w600)),
            ],
          ) : Align(
            alignment: Alignment.topRight,
            child: IconButton(
              onPressed: plantLogic.clearImage,
              icon: const CircleAvatar(
                backgroundColor: Colors.black26,
                radius: 12,
                child: Icon(Icons.close, size: 14, color: Colors.white),
              ),
            ),
          ),
        ),
      );
    });
  }

  void _showImagePickerSubmenu() {
    Get.bottomSheet(
      Container(
        padding: const EdgeInsets.all(24),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt_rounded, color: Color(0xFF10b981)),
              title: const Text('Take a Photo'),
              onTap: () {
                plantLogic.pickImage(ImageSource.camera);
                Get.back();
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_rounded, color: Color(0xFF10b981)),
              title: const Text('Choose from Gallery'),
              onTap: () {
                plantLogic.pickImage(ImageSource.gallery);
                Get.back();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return Obx(() => GestureDetector(
      onTap: plantLogic.isLoading.value ? null : () async {
        final success = await plantLogic.savePlantingRecord();
        if (success) {
          widget.onDismiss();
        }
      },
      child: Container(
        height: 56,
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [Color(0xFF10b981), Color(0xFF059669)],
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF10b981).withValues(alpha: 0.3),
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Center(
          child: plantLogic.isLoading.value
              ? const CircularProgressIndicator(color: Colors.white)
              : Text('Save Record',
                  style: GoogleFonts.outfit(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: Colors.white)),
        ),
      ),
    ));
  }

  Widget _buildCancelButton() {
    return GestureDetector(
      onTap: widget.onDismiss,
      child: Container(
        height: 50,
        width: double.infinity,
        color: Colors.transparent,
        child: Center(
          child: Text('Dismiss',
              style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: Colors.black38)),
        ),
      ),
    );
  }
}
