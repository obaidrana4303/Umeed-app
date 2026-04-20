import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:umeed_app/core/controllers/user_controller.dart';
import 'package:umeed_app/core/themes/app_colors.dart';
import 'package:umeed_app/core/utils/cache_manager.dart';
import 'package:umeed_app/core/utils/snackbar_utils.dart';
import 'package:umeed_app/data/services/dashboard_sync_service.dart';
import '../../startup/logic.dart';

class GoalBottomSheet extends StatefulWidget {
  final double currentGoal;
  const GoalBottomSheet({Key? key, required this.currentGoal}) : super(key: key);

  @override
  State<GoalBottomSheet> createState() => _GoalBottomSheetState();
}

class _GoalBottomSheetState extends State<GoalBottomSheet> {
  late double _tempGoal;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _tempGoal = widget.currentGoal > 0 ? widget.currentGoal : 50.0;
  }

  Future<void> _saveGoal() async {
    final userId = UserController.to.user?.uid;
    if (userId == null) return;

    setState(() => _isSaving = true);
    try {
      final currentMonth = DateFormat('yyyy-MM').format(DateTime.now());

      // 1. Write to Firestore
      await FirebaseFirestore.instance
          .collection('users')
          .doc(userId)
          .collection('goals')
          .doc(currentMonth)
          .set({
        'monthlyco2GoalKg': _tempGoal,
        'month': currentMonth,
        'setAt': FieldValue.serverTimestamp(),
      });

      // 2. Cache locally
      await CacheManager.saveMonthlyGoal(_tempGoal, currentMonth);

      // 3. Sync dashboards
      await DashboardSyncService.instance.syncOnResume(userId);

      Get.back();
      SnackbarUtils.showSuccess('Goal Set', 'Your monthly target has been updated to ${_tempGoal.toInt()}kg.');
    } catch (e) {
      SnackbarUtils.showError('Error', 'Failed to save goal: $e');
    } finally {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final StartupLogic controller = Get.find<StartupLogic>();
    final DarkAppColors darkColors = DarkAppColors();
    final LightAppColors lightColors = LightAppColors();
    final colors = controller.isSwitched.value ? darkColors : lightColors;

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: colors.bg,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: colors.accent.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Set Monthly CO₂ Goal',
            style: GoogleFonts.outfit(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: colors.text,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'How much CO₂ do you want to offset this month?',
            textAlign: TextAlign.center,
            style: GoogleFonts.inter(
              fontSize: 14,
              color: colors.muted,
            ),
          ),
          const SizedBox(height: 40),
          Text(
            '${_tempGoal.toInt()} kg',
            style: GoogleFonts.outfit(
              fontSize: 48,
              fontWeight: FontWeight.w900,
              color: colors.accent,
            ),
          ),
          const SizedBox(height: 12),
          SliderTheme(
            data: SliderThemeData(
              activeTrackColor: colors.accent,
              inactiveTrackColor: colors.accent.withValues(alpha: 0.1),
              thumbColor: colors.accent,
              overlayColor: colors.accent.withValues(alpha: 0.1),
              valueIndicatorColor: colors.accent,
              valueIndicatorTextStyle: const TextStyle(color: Colors.white),
            ),
            child: Slider(
              value: _tempGoal,
              min: 10,
              max: 500,
              divisions: 49,
              label: '${_tempGoal.toInt()}kg',
              onChanged: (val) => setState(() => _tempGoal = val),
            ),
          ),
          const SizedBox(height: 40),
          SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton(
              onPressed: _isSaving ? null : _saveGoal,
              style: ElevatedButton.styleFrom(
                backgroundColor: colors.accent,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                elevation: 0,
              ),
              child: _isSaving
                  ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                    )
                  : Text(
                      'Save Monthly Goal',
                      style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
            ),
          ),
          const SizedBox(height: 12),
        ],
      ),
    );
  }
}
