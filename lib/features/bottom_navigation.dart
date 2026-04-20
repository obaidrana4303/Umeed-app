import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:umeed_app/features/community/view.dart';
import 'package:umeed_app/features/home/view.dart';
import 'package:umeed_app/features/profile/view.dart';
import 'package:umeed_app/features/startup/logic.dart';

import '../core/themes/app_colors.dart';

class BottomNav extends StatefulWidget {
  const BottomNav({super.key});

  @override
  State<BottomNav> createState() => _BottomNavState();
}

class _BottomNavState extends State<BottomNav> {
  int _selectedIndex = 0;
  final StartupLogic controller = Get.find<StartupLogic>();
  final DarkAppColors darkColors = DarkAppColors();
  final LightAppColors lightColors = LightAppColors();

  final List<Widget> _pages = [HomePage(), CommunityPage(), const ProfilePage()];

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final isDark = controller.isSwitched.value;
      final BaseAppColors colors = isDark ? darkColors : lightColors;

      return Scaffold(
        extendBody: true, // Allows body to go behind the navbar
        backgroundColor:
            isDark ? darkColors.bg : colors.bg, // Match theme background
        body: _pages[_selectedIndex],
        bottomNavigationBar: Container(
          // No margin = Full width
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0B1F18) // Matching the dark green
                : colors.surface,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(35), // Rounded top corners only
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.2), // Adjusted opacity
                blurRadius: 20,
                offset: const Offset(0, -5), // Shadow pointing up
              ),
            ],
            border: Border(
              top: BorderSide(
                color: colors.glassBorder.withValues(alpha: 0.1),
                width: 1,
              ),
            ),
          ),
          child: SafeArea(
            child: Container(
              height: 70,
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _buildNavItem(0, Icons.home_rounded, "HOME", colors),
                  _buildDivider(colors),
                  _buildNavItem(1, Icons.groups_rounded, "COMMUNITY", colors),
                  _buildDivider(colors),
                  _buildNavItem(2, Icons.person_rounded, "PROFILE", colors),
                ],
              ),
            ),
          ),
        ),
      );
    });
  }

  Widget _buildDivider(BaseAppColors colors) {
    return Container(
      width: 1,
      height: 20,
      color: colors.muted.withValues(alpha: 0.2),
    );
  }

  Widget _buildNavItem(
    int index,
    IconData icon,
    String label,
    BaseAppColors colors,
  ) {
    final isSelected = _selectedIndex == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => _onItemTapped(index),
        behavior: HitTestBehavior.opaque,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              color: isSelected
                  ? colors.accent
                  : colors.muted.withValues(alpha: 0.6),
              size: 26,
            ),
            if (isSelected) ...[
              const SizedBox(height: 4),
              Text(
                label,
                style: GoogleFonts.inter(
                  color: colors.accent,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
